import Foundation

/// What the Home Screen widget shows, built from the store only. The widget draws this and nothing ahead of a write.
/// Rows keep Today's order and come from `Ordering.today`, and each mark from `Habit.state(on:today:)`, so the widget
/// follows the same rules as Today, no set days and pauses included.
public struct WidgetSnapshot: Equatable, Sendable {
    public struct Row: Equatable, Sendable, Identifiable {
        public var id: UUID
        public var name: String
        public var symbolName: String
        public var kind: HabitKind
        public var state: DayState
        /// The day's total, for the intent's check that nothing changed since the widget drew.
        public var total: Int
        /// The count line for a counted habit, nil for a yes-or-no one.
        public var countLine: String?
        public var tapAmount: Int?
        public var paused: Bool
        /// The unit, for VoiceOver's "Adds 250 ml".
        public var unit: String = ""
        /// Today's rule has no set days, so nothing is owed, logged or not.
        public var noSetDays: Bool = false
    }

    public var day: DayKey
    /// The header reads "Paused" while a pause with no habit covers the day.
    public var paused: Bool
    public var rows: [Row]
    /// False when there are no habits at all, for "Nothing to track yet".
    public var hasHabits: Bool

    public init(day: DayKey, paused: Bool, rows: [Row], hasHabits: Bool) {
        self.day = day
        self.paused = paused
        self.rows = rows
        self.hasHabits = hasHabits
    }

    /// A widget tap logs only if the widget still shows today and the total it drew. Otherwise the widget
    /// redraws and nothing is written, so a row drawn before midnight never logs the new day, and a second
    /// tap on a row not yet redrawn never takes the first log back.
    public static func accepts(shownDay: Int, shownTotal: Int, today: DayKey, currentTotal: Int) -> Bool {
        shownDay == today.rawValue && shownTotal == currentTotal
    }

    /// The rows that fit in `room`. When all fit, Today's order. When some must be dropped, the rows are
    /// chosen at the day's first draw and `kept`, so a logged row stays and shows its mark, and nothing moves
    /// under the next tap. At that first draw, rows still to do (nothing logged, or part done) take the places
    /// first, each group in Today's order. While paused nothing is owed: Today's order. `chosenRows` says
    /// when kept rows give way.
    public func shownRows(room: Int, kept: [UUID] = []) -> [Row] {
        guard rows.count > room else { return rows }
        let byID = Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        if paused && kept.isEmpty { return Array(rows.prefix(room)) }
        let ranked = paused ? rows : rows.filter(isToDo) + rows.filter { !isToDo($0) }
        // A kept row that has gone (archived, or not scheduled after an edit) leaves its place to the next
        // row still to do; the others stay where they were.
        var shown: [Row] = []
        var filler = ranked.filter { row in !kept.contains(row.id) }.makeIterator()
        for id in kept.prefix(room) {
            if let row = byID[id] { shown.append(row) } else if let next = filler.next() { shown.append(next) }
        }
        while shown.count < room, let next = filler.next() { shown.append(next) }
        return shown
    }

    /// A row that asks for a tap: nothing logged, or part done. A habit paused on its own is not owed, and
    /// neither is one with no set days today.
    private func isToDo(_ row: Row) -> Bool {
        !row.paused && !row.noSetDays && (row.total <= 0 || row.state == .partDone)
    }

    /// The rows chosen for each room size, 1 to 4, given what was kept earlier today. With `rechooseSettled`,
    /// each settled kept row (nothing left to do) gives its place to the next row still to do that is not
    /// shown, in Today's order, and the rows still to do stay where they are. So one row left part done, or
    /// skipped, never keeps the done rows on the widget all day. The provider passes it only a while after the
    /// last widget tap, so a row never moves straight after the tap that logged it.
    public func chosenRows(kept: [Int: [UUID]], rechooseSettled: Bool = false) -> [Int: [UUID]] {
        let byID = Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return Dictionary(uniqueKeysWithValues: (1...4).map { room in
            var keep = Array((kept[room] ?? []).prefix(room))
            if rechooseSettled { keep = givingWay(keep, byID: byID) }
            return (room, shownRows(room: room, kept: keep).map(\.id))
        })
    }

    /// True when some room shows a settled row while a row not shown is still to do, so a later draw would
    /// change it. The provider uses it to ask for a reload then.
    public func hasSettledRoom(kept: [Int: [UUID]]) -> Bool {
        let byID = Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return kept.contains { room, ids in
            let shown = Array(ids.prefix(room))
            return givingWay(shown, byID: byID) != shown
        }
    }

    /// `ids` with each settled row replaced, in its place, by the next row still to do that is not shown.
    /// A row that has gone is left for `shownRows` to fill.
    private func givingWay(_ ids: [UUID], byID: [UUID: Row]) -> [UUID] {
        let shown = Set(ids)
        var waiting = rows.filter { !shown.contains($0.id) && isToDo($0) }.makeIterator()
        return ids.map { id in
            guard let row = byID[id], !isToDo(row), let next = waiting.next() else { return id }
            return next.id
        }
    }

    /// The widget's mark size. Its diamond (68% of the mark) sits well above the 12 point jump in the cut.
    public static let markSize: CGFloat = 24

    /// `totals` is the day's raw totals by habit, from one day-filtered fetch, so the widget never loads
    /// a habit's whole history. nil reads them from each habit, for tests.
    @MainActor
    public static func make(habits: [Habit], sharedPauses: [Pause], today: DayKey, totals: [UUID: Int]? = nil,
                            locale: Locale = .autoupdatingCurrent) -> WidgetSnapshot {
        let split = Ordering.today(habits, day: today)
        let rows = split.scheduled.map { habit -> Row in
            let total = totals.map { $0[habit.id] ?? 0 } ?? habit.total(on: today)
            let state = habit.state(on: today, today: today, total: total, sharedPauses: sharedPauses)
            let paused = habit.isPaused(on: today, sharedPauses: sharedPauses)
            let count = habit.kind == .counted
                // The raw total can be negative after edits on two devices; the line shows 0, as Today does.
                ? CountText.todayLine(total: max(0, total), target: habit.rule(on: today).target, unit: habit.unit,
                                      noSetDays: state == .noSetDays, paused: paused, locale: locale)
                : nil
            return Row(id: habit.id, name: habit.name, symbolName: habit.symbolName, kind: habit.kind, state: state,
                       total: total, countLine: count, tapAmount: habit.tapAmount, paused: paused, unit: habit.unit,
                       noSetDays: habit.hasNoSetDays(on: today))
        }
        return WidgetSnapshot(day: today, paused: SharedPauseStatus.of(sharedPauses, today: today).isPaused,
                              rows: rows, hasHabits: !Ordering.sorted(habits).isEmpty)
    }

    /// Entry dates: now, then each day start ahead. Pauses begin and end on day boundaries, so each pause edge
    /// is a day start too. The widget reloads after the last.
    public static func entryDates(clock: HabitClock, days: Int = 2) -> [Date] {
        var dates = [clock.now()]
        var next = clock.nextDayStart(after: clock.now())
        for _ in 0..<days {
            dates.append(next)
            next = clock.nextDayStart(after: next.addingTimeInterval(60))
        }
        return dates
    }
}

extension HabitClock {
    /// The next instant the day turns over, after `date`. On a daylight-saving night with no such hour,
    /// the calendar gives the next valid time.
    public func nextDayStart(after date: Date) -> Date {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let c = gregorian.dateComponents([.year, .month, .day], from: date)
        var candidate = gregorian.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: dayStartHour))!
        while candidate <= date {
            let d = gregorian.date(byAdding: .day, value: 1, to: gregorian.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12))!)!
            let n = gregorian.dateComponents([.year, .month, .day], from: candidate > d ? candidate : d)
            candidate = gregorian.date(from: DateComponents(year: n.year, month: n.month, day: n.day, hour: dayStartHour))!
        }
        return candidate
    }
}
