import Foundation
import HabitKit

/// The widget's rows for each day, chosen the first time that day is drawn, including a day ahead in the
/// timeline, and kept between widget taps. Stored in the shared settings by day, so a redraw after a tap keeps
/// every row where it was, the first tap of a day included. A log made outside the widget lets them be chosen
/// again, and a while after the last tap each done row gives way to one still to do. See
/// `WidgetSnapshot.chosenRows`.
enum WidgetRows {
    private static let key = "widgetRowsByDay"

    /// Rows by day, then by room, as stored.
    typealias Stored = [String: [String: [String]]]

    static var stored: Stored {
        SharedStore.defaults.dictionary(forKey: key) as? [String: [String: [String]]] ?? [:]
    }

    static func kept(on day: DayKey, in all: Stored = stored) -> [Int: [UUID]] {
        var result: [Int: [UUID]] = [:]
        for (room, ids) in all[String(day.rawValue)] ?? [:] {
            if let room = Int(room) { result[room] = ids.compactMap(UUID.init(uuidString:)) }
        }
        return result
    }

    private static let lastTapKey = "widgetLastTap"
    /// How long after a widget tap the rows stay as they are before settled rows give way to rows still to do.
    static let settleTime: TimeInterval = 30 * 60

    /// Called by a widget tap that wrote.
    static func noteTap(at date: Date) { SharedStore.defaults.set(date.timeIntervalSince1970, forKey: lastTapKey) }

    static var lastTap: Date? {
        let t = SharedStore.defaults.double(forKey: lastTapKey)
        return t > 0 ? Date(timeIntervalSince1970: t) : nil
    }

    /// A log or change made outside the widget (in the app, Shortcuts or NFC) lets the rows of `today` and
    /// every day ahead be chosen again at the next draw, rows still to do first, so a new order or schedule
    /// shows. Rows are kept only between widget taps, where a moving row would be under the thumb.
    static func forget(_ today: DayKey) {
        SharedStore.defaults.set(stored.filter { (Int($0.key) ?? 0) < today.rawValue }, forKey: key)
    }

    /// Saves the rows for `days`, keeping no day before `today`. `read` is what the timeline read at its start.
    /// A day another process changed since then, as `forget` does, is left as that process wrote it, so a
    /// timeline never writes back rows that were just let go.
    static func keep(_ rows: [DayKey: [Int: [UUID]]], today: DayKey, read: Stored) {
        let now = stored
        var all = now.filter { (Int($0.key) ?? 0) >= today.rawValue }
        for (day, byRoom) in rows {
            let name = String(day.rawValue)
            guard now[name] == read[name] else { continue }
            all[name] = Dictionary(uniqueKeysWithValues: byRoom.map { (String($0.key), $0.value.map(\.uuidString)) })
        }
        SharedStore.defaults.set(all, forKey: key)
    }
}
