# Findings

The one list of review findings that are still open. Every lens is given this file. Read it at the start of each milestone. Settled findings are in `docs/reviews/` and `docs/decisions.md`.

Status is one of: owed (with the milestone), gate (a test that must pass), guess (decided without a review of the final version).

## Gates

| Milestone | Test | If it fails | Set by |
|---|---|---|---|
| 4 | Add plus alone against plus with dot (a counted habit with no set days) to the blur test in `tools/marks/small_shapes.py`. It passes at 0.25 | Enlarge the dot under a plus, or draw it in the secondary colour | Colour vision and low vision, 16 Nov. `nodays-mark-3x-*.png` |
| 3, owner's device | The widget in clear and tinted modes, on the lightest wallpaper, keeps 3:1 for marks and 4.5:1 for text | Use the system's vibrant foreground. If it still fails, the widget ships without clear mode support | Low vision, 15 Nov. Seen in `m3-w-clear.png` |
| 4 | History month strip and the Habit detail year grid at the largest text size, and under a blur test, in Pen and ink, Pencil and Watercolor. Includes "Not logged" against an empty today, with Show days not logged on (`notlogged-*.jpg`). Includes today's year cell holding the split diamond, with and without Increase Contrast: inside today's outline the gap is 0.63 pt, and 0.38 pt with Increase Contrast. Each check uses a 3x simulator crop, not the 1.5x screenshots. Re-run the neighbour blur check whenever the diamond gap or the mark inset changes. Where larger text grows a year or strip cell past 12 points, the diamond takes the hairline: check that size too | Month moves to milestone 12. History becomes Week only, with no control. If only today's cell fails, today's outline in the year grid goes outside the mark, or the diamond gap is never less than 1 pt | Product owner and low vision, 15 Nov. Today's split diamond: colour vision and low vision, 16 Nov, `SmallMark.swift` today box. Seen in `sheet-hist-month.png` |
| 3, owner's device | On a device with VoiceOver, the rotor offers Audio Graph on the Habit detail year grid | Wrap the grid in `.accessibilityElement(children: .contain)` and test again. If it still fails, put the descriptor on one element that sums up the year | Accessibility, 15 Nov. `App/History/HabitDetailView.swift`, YearGrid |
| 3, owner's device | One signed, sandboxed run of the Mac app with the owner's free account: export to a picked folder, import from it, and open the App Group store | Unsigned builds run without the sandbox, so no test has exercised it. If it fails, find the missing entitlement or profile and bring it to the owner | Release engineer, 15 Nov. `Config/Habit-macOS.entitlements` |
| 4 | On a device at 100%, two split diamonds side by side in a History month row do not read as the system up-down chevron of a menu | Try the 10-degree tilted gap Pencil uses, and run the blur test again | Senior designer, colour vision and low vision, 16 Nov. Seen in `history-month-paper.jpg`, Read row |
| 6 | The Watch's mark sizes are added to the same test | Size the Watch mark clear of 12 points | Colour vision and low vision, 16 Nov |
| 3, owner's device | On a device with VoiceOver, "Not scheduled today" reads "Not scheduled today, 1 habit, button, collapsed", and "expanded" once open. XCUITest finds the button and its disclosure triangle but cannot read the open state | Add `.accessibilityValue` with "Collapsed" or "Expanded" and check it is not read twice | Accessibility (PR #7 review), 16 Nov. `TodayView.swift`, `testTheNotScheduledGroupReadsItsCountAndOpens` |
| 3, owner's device | The widget on a Home Screen: a tap on a row logs it and its mark changes; the first tap after the day start keeps that row in place with its mark (neurodiversity, 18 Nov); a widget tap with the app running keeps the rows in place (tired daily user, 18 Nov); a tap on a row drawn before the day turned over writes nothing and redraws. After a widget log, opening the app that was already running shows the log, and a tap on the same row in the app takes it back (release engineer, 18 Nov; if not, refresh the context when the app becomes active). Shortcuts lists "Log a habit" once (release engineer; if twice, make it not discoverable in the widget build). Change the time zone with the app closed: the widget follows the local day by the next day start, and a tap meanwhile writes nothing and redraws (QA, 21 Dec; if it stays wrong, reload on the significant time change) | If a tap does not log, check the App Group store path in the widget. If a stale tap logs, the rule in `WidgetSnapshot.accepts` is not reached | Milestone 3 build, 18 Nov. `Shared/WidgetLogIntent.swift` |
| 3, owner's device | The widget in StandBy and on the iPad lock screen while locked: the rows are redacted and the "Today" header shows | Check `.privacySensitive()` on the widget's rows reaches the system. If not, hide the rows with `\.redactionReasons` | Security and privacy, 18 Nov. `Shared/WidgetViews.swift` |
| 3, owner's Mac | The View and Habit menus on the Mac: each item acts on History, Habit detail or the selected Today row, the arrow keys move the selection, and Export a Copy opens the save panel with its warning. The Import panel shows no export wording | Fix the item that fails. No UI test runs on the Mac | Milestone 3 build, 18 Nov. `App/HabitApp.swift`, `ImportPresenter` |
| 7 | Nudges make no reminder for a habit whose rule on that day has no set days. Test: the nudge schedule for a mask 0 habit is empty | Nudges skip `hasNoSetDays(on:)` days | Senior software engineer, QA, neurodiversity, 16 Nov. `Habit+Logic.swift` |
| 12 | New habit, Edit habit, the symbol picker, Today's pause line, the Pause for dates form and the widget header with "Paused" and the more line, in Arabic and Hebrew, and in a double-length pseudo-locale: right-to-left order of the symbol row and More, the day buttons, and chips at 40% longer text | Fix the layout found. Day labels already fall back where letters repeat (`dayButtonTextsDifferInEveryLocale`) | Content designer, 16 Nov. `Pickers.swift`, `HabitFormView.swift` |
| 12 | The day list in German and Finnish at AX5: no weekday name ("Donnerstag", "keskiviikko") breaks inside the word | Apply `.minimumScaleFactor` with one shared scale for all seven names | Typographer, 16 Nov. `Pickers.swift`, DayButtons list |
| 12 | The system offers to save an export password that has no account or domain | The export screen does not mention saving | Security and privacy, 15 Nov |

## For the owner

None open.

## Gates passed

| Milestone | Test | Result |
|---|---|---|
| 3 | Bring back offers to pause the span the habit was archived, and a run keeps through it | Passed. `BringBackOffer` in `PauseDatesView.swift`. Test: "Pausing: bring back" in `PausingTests.swift`, current run 8 after the pause |
| 3 | The widget's mark size is in the diamond cut test | Passed. The widget's `MarkView(size: 24)` is a literal in `Shared/WidgetViews.swift`, which the source check reads; 24 × 0.68 is above 12. `WidgetSnapshot.markSize` |
| 3 | The widget follows the no-set-days rule | Passed. `WidgetSnapshot.make` uses `Ordering.today` and `Habit.state`. Test: "Widget snapshot" in `PausingTests.swift`, a mask 0 habit holds `.noSetDays` |
| 3 | After a log at AX5, the logged row's control does not intersect the Undo line | Passed. `testAtTheLargestSizeTheLoggedRowScrollsClearOfTheLine` |
| 3 | The small widget at AX5 fits its 138 points, and no name shrinks | Passed after the owner's choice (a), 21 Dec: the small widget's text stops at AX2 and `.minimumScaleFactor` is gone. Board at AX5, `ax5-widget-paper.jpg` |
| Merge of PR #12 | The owner's Mac test of New habit and Edit habit: Cancel and Add show in the sheet and work, Return adds, Esc cancels | Passed, owner, 17 Nov, with Mac test part 3 |
| 2 | Contrast of every mark and text token, measured on a simulator against the worst pixel of each paper | Passed. Paper text 17.73, secondary 6.88, tertiary 4.87. Ink text 16.29, secondary 8.34, tertiary 5.22. Marks 3.54 to 5.06. `AppUITests/ContrastUITests.swift` |
| 2 | Import size and count limits are set, and a file over them is refused with nothing written | Passed. `ImportLimits`, tested by `HistoryTests.swift`, including a file at every limit that imports in full |
| 2 | The small diamond (year grid, History month strip, small key) blurs apart from every other small state, with a pass mark of 0.25 | Passed after a change. A whole diamond measured 0.16 against done. It is now split by a flat gap of 2.5 units in a 12-unit cell and measures 0.38 in Pen and ink. On 16 Nov the rule became one cut at every size: up to 12 points 2.5 units in 12 of the mark's width, above 12 points a 1.25 point hairline, so the full-size diamond in MarkView gains a hairline. Measurements in `docs/m4-blur-test.md` on `docs/milestone-4-design`. `SmallMark.diamondCut` and `cutDiamond`, tested by `SmallDiamondTests`. Seen in `history-month-paper.jpg`, `detail-year-paper.jpg` |

## Owed

| Milestone | Item | Where seen |
|---|---|---|
| 12 | `WidgetLogIntent.perform` has no test of its own: only the rule it calls (`accepts`) is tested. The owner's widget gate covers it on a device | QA, 18 Nov. `Shared/WidgetLogIntent.swift` |
| 12 | The Pause for dates impact line counts active habits only. An archived habit's days change too, unseen | QA, 18 Nov. `Pausing.swift`, `PauseImpact.of` |
| 12 | No UI test covers the dates form, Keep paused, the Bring back dialog or Remove with Undo. Kit tests cover the rules | QA, 18 Nov. `AppUITests` |
| 12 | No way to pause one habit for past dates. "Pause this habit" starts today, and a dated pause covers every habit, so pausing after the fact for one habit costs the others' done marks. Time blindness means a pause is often seen as needed only afterwards | Neurodiversity, 18 Nov. `PauseDatesView.swift`, `HabitFormView.swift` pauseSection. The product owner, 18 Nov, would build it as the same form for one habit with its dates listed in Edit. That needs its own resume, impact and Undo rules, more than a form parameter, so by the product owner's own limit it is owed to 12. Until then Habit detail has no dates link, so no page about one habit pauses every habit (senior designer, returning user) |
| 3, unchecked | Two fixes made after the senior software engineer's and QA engineer's fix check, 21 Dec, which no lens has seen; both lenses used their two rounds. When Undo pause, Remove or Resume tomorrow removes a pause, the undo that made it leaves the Edit menu (`AppModel.dropUndos`, QA). The widget's count sheet flag is set and cleared by the sheet's own appear and disappear, so a window closed with the sheet up clears it (senior software engineer). The Command-Z part is in the owner's Mac gate | `App/Root/AppModel+Pausing.swift`, `App/Root/RootView.swift` |
| 3, unchecked | The small widget's text stops growing at AX2, the owner's choice of 21 Dec, and the paused small widget's header stays at the standard size at accessibility sizes. Measured on the board at AX5 with a temporary fixture name: "Stretching before bed" on two lines and its mark end about 19 points above the bottom padding, and "Today", "5 more" and the pause symbol keep to one line (before, "To-day" broke and the count read "5 m…"). No lens has seen it; the typographer used its rounds. Look at `ax5-widget-paper.jpg` and the paused board at AX5 | Typographer and QA, 21 Dec. `Shared/WidgetViews.swift` `TodayWidgetView.body` and `header` |
| 4 | Habit detail, Month and Year, for a habit brought back after a long archive: the archived span now draws as a band of paused dashes where it drew nothing. Check it does not make the gap louder than silence | Neurodiversity, 18 Nov. No screenshot yet. `AppModel.bringBack` |
| 3, confirmed | The widget's rows: settle and forget rules, then each done row giving way in its place, no-set-days rows not to do, and a widget-opened count sheet keeping the rows. Passed by the tired daily user and the behavioural scientist in their second look, 21 Dec. The real delay of the reload WidgetKit runs after the settle time is in the owner's widget gate | `WidgetSnapshot.chosenRows`, `givingWay`, `App/Root/RootView.swift` didSave |
| 3, confirmed | The widget's rows are stored for each day ahead, so the first tap of a day keeps the rows drawn (`theFirstTapOfADayKeepsTheRowsDrawnAhead`). Passed by the neurodiversity expert at this stop, 18 Nov. The saving in the provider is not automated; it is in the owner's widget gate | `Shared/WidgetRows.swift`, `Widget/HabitWidget.swift` |
| 4 | A screenshot of Remove on an earlier pause that no other pause covers, showing its impact lines | Neurodiversity, 18 Nov. `pause-form-paper.jpg` shows only "You can undo this." because Pause everything covers its days |
| 12 | The Pause for dates list with about 20 earlier pauses stays scannable | Returning user, 18 Nov. `pause-dates-paper.jpg` |
| 12 | The four UI test files from earlier milestones raise Swift 6 actor warnings on a clean build (ContrastUITests, HistoryUITests, ScrollUITests, TodayUITests). PausingUITests is fixed with `@MainActor` and an async `setUp`; the same change fixes the others | Seen on a clean `build-for-testing`, 18 Nov |
| 3, owner's device | A widget tap that opens the app lands in the right place: count sheet, New habit, Today, including with Edit open and with the import or export sheet open (those two are not closed by `RootView.open`). A place older than ten seconds is never opened | UI and UX designer, first-day user, 18 Nov. `Shared/WidgetOpenIntent.swift`, `RootView.open` |
| 3, owner's Mac | The Habits menu with a habit and everything both paused today, and Command-Z after a pause. Pause, then log, then Command-Z twice: the second takes the pause back (UI and UX designer, 18 Nov). After Command-Z on a pause change, its Undo line is gone; after the line's Undo, the Edit menu has no entry for it. Pause a habit, log another, click Undo pause on the first, then Command-Z three times: nothing traps and the pause state is as before (senior software engineer, QA, 21 Dec) | Human factors, 18 Nov. `App/HabitApp.swift` |
| 12 | Pause Undo across a day turn: an Undo line or Command-Z used after the day turns over acts with the day it was made on. Test what it does, and that Undo after Keep paused was already tapped changes nothing | Human factors, 18 Nov. `App/Root/AppModel+Pausing.swift` offerUndo |
| 3, confirmed | Commit 8207a27 and its follow-ups (fresh widget places, forms kept open, 44 point more line, Undo on the You switch). Passed by the UI and UX designer and the first-day user at this stop, 18 Nov | `Shared/WidgetOpenIntent.swift`, `RootView.open` |
| 4 | The paused dash in History Week and Month and Habit detail Month and Year, beside done, part done and the diamond, both appearances, 3x crops, and against the small dot under the blur test. Every paused day in `detail-paused` has a log | Colour vision, 18 Nov |
| 4 | The widget board at AX1 and AX3, small and medium; an Undo line with a 40 character name at AX5 | Typographer, 18 Nov. `ax5-widget-paper.jpg` |
| 12 | The widget catalog holds only the two plural entries. Its other strings, the widget gallery's name and description and the intents' titles among them, are not in it, so a translation leaves the widget in English. Commit them, with a SourceChecks test that every string literal in `Widget/` and `Shared/Widget*` is in the widget catalog | Typographer, 18 Nov. `Widget/Localizable.xcstrings` |
| 3, owner's Mac | Command-E opens Edit habit with Today focused and with text selected in a sheet; the Habits menu and the Settings window on Pause for dates. If Command-E is taken, use Option-Command-E | Industrial designer, 18 Nov. `App/HabitApp.swift` |
| 3, owner's device | The medium widget at AX5 on a Home Screen shows two rows when both names fit on one line each. The debug board shows one; `ViewThatFits` falls back to one when two do not fit, so nothing clips either way | Industrial designer, round two, 18 Nov. `ax5-widget-paper.jpg`, `TodayWidgetView.rooms` |
| 12 | Whether the @Query of shared pauses passed through the environment redraws every Today row on each log. Measure with `Self._printChanges()` in HabitRow or the SwiftUI instrument, logging one of 30 fixture habits: one row body should run. If all redraw, pass an Equatable list of start and end days | Performance, 18 Nov. `RootView.swift` sharedPauses. Owed to 12, not this stop: it needs the SwiftUI instrument on a large fixture, with the Polish performance pass; the scroll check in the definition of done measures grain, which this does not change |
| 12 | Time the Pause for dates form and the widget's timeline with a three-year, fifteen-habit fixture: `impactLines` under 8 ms per draw, the widget process's memory flat as history grows | Performance, 18 Nov. Fixed by reading totals once; not measured. Owed to 12 with the same Instruments pass |
| 3, confirmed | The widget's count line clamps a negative day total to 0 (`aNegativeDayTotalReadsAsNothingLogged`). Passed by the performance lens at this stop, 18 Nov | `WidgetSnapshot.make` |
| 13 | At AX5 with a pause, Today's heading, date and pause line fill most of the screen, and the 118 point scene card above them would push the first habit row under the tab bar. Test: an AX5 shot of today-paused with the scene card on the smallest iPhone shows the first habit's name above the tab bar. If it fails, put to the layout lenses: hide the card at accessibility sizes, let it scroll away above the heading, or fold Resume tomorrow into the pause line. Also fix where the card sits relative to the large title | Illustrator, 18 Nov. `ax5-today-paused-paper.jpg`, `TodayView.swift` 46-53 |
| 12 | You's Archived list still draws Bring back with the system's bordered style, from milestone 2. Milestone 3's pause buttons now use the style's outlined capsule. "Choose a date" in the dates form stays bordered, to match the system date chips beside it | Senior designer, 18 Nov. `YouView.swift` 209, `PauseDatesView.swift` |
| 12 | "Add a past day" in Habit detail draws its outlined capsule by hand; it should use `.outlinedCapsule`, with a filled variant for its first-use state | Senior designer, 18 Nov. `HabitDetailView.swift` 135-145 |
| 4 | The outlined capsule turns to a rounded rectangle at accessibility sizes, so a wrapped label clears its ends (`ax5-today-paused-paper.jpg`). Made after the senior designer's second round; no lens has seen it | Senior designer, 18 Nov. `ResolvedStyle.swift` OutlinedCapsuleButtonStyle |
| 12 | History month with many habits has no screenshot | `m2-hist-many.png` is Week only |
| 4 | Marks in a History row are small beside text at the largest size. If the cells grow, lift the cap on the week header letters (`.dynamicTypeSize(...xxxLarge)` in `HistoryWeekHeader`) | `ax-history.png`, `ax5-history-paper.jpg` |
| 12 | No screen was checked on a phone smaller than 393 by 852 points | `sheet-ax.png` |
| 12 | Swipe to change period in Habit detail and History, beside the arrows. Needs a check that it does not fight the back swipe | Human factors, 15 Nov. `detail-month-paper.jpg` |
| 12 | "What the marks mean" in Habit detail sits below the stats, out of view, and is missing before the first log | First-day user, 15 Nov. `HabitDetailView.swift`, `detail-month-paper.jpg` |
| 12 | Weekday labels in the Habit detail week shrink one by one, so a row can mix sizes, most in longer languages | Typographer, 15 Nov. `HabitDetailView.swift`, WeekGrid |
| 12 | A file picker that fails to open a file shows nothing | UI and UX designer, 15 Nov. `ImportExport.swift`, `ImportPresenter` |
| 12 | Habit detail for a no-set-days habit says nothing about why Current run is missing. A line such as "Runs count set days. This habit has none." waits for the wording lenses | Behavioural scientist, content designer, 16 Nov. `HabitDetailView.swift`, StatsBlock |
| 12 | The marks board and the small keys have no "No set days" entry. The dot's entry reads "Not scheduled" | Accessibility, 16 Nov. `YouView.swift`, `CalendarParts.swift` |
| 12 | No UI run covers the form opened after travel or a day-start change, where today's rule differs from the latest one. The kit covers `ruleForEditing` and `rule(on:)` | QA, 16 Nov. `HabitFormView.swift` init |
| 12 | Package tests run on iOS only when run on the simulator (`xcodebuild test -scheme HabitKit`). Add that run to the definition-of-done walk | Senior software engineer, 16 Nov |
| 12 | At accessibility sizes a Today row's control sits on its own line below the name and count, where it can read as part of the next row. This came before the form work | First-day user, 16 Nov. `ax5-nodays-today-paper.jpg` |
| 12 | `.disabled` on controls drawn in a style colour dims them a second time, below the text floor. Check DaySheet.swift:149 and :155 and CalendarParts.swift:121 and :127, as the day shortcuts were fixed | Colour vision and low vision, 16 Nov |
| 3, owner's Mac | Mac form, for the owner's test after the merge gate: the segmented Logging control's width, a focus ring on plain fields and day buttons, `.searchable` and the title in the symbol picker sheet | Apple industrial designer, 16 Nov. `HabitFormView.swift`, `Pickers.swift` |
| 4 | Pencil dark version and Pencil marks board | `docs/spec.md`, Pencil |
| After 13 | Habit detail in two columns on the Mac, and a popover for a past day | `docs/spec.md`, Mac window |

## Not adopted

| Finding | Reason |
|---|---|
| Remove "Choose at least one day." and "No days chosen" from the string catalogs (senior software engineer, 16 Nov) | Neither is in a committed catalog. Both are in Xcode's uncommitted rewrite of the working copy, which marks them stale itself |
| An empty Habit detail should show an empty week, to show the shape of the screen (first-day user) | The spec asks for one sentence and Add a past day. An empty grid on day one reads as days not logged |
| A "Set to" control on the day sheet (human factors) | The "makes" line removes the sum with no new control |
| Shorten the widget's settle time from thirty minutes to five or ten (behavioural scientist, 21 Dec) | With each done row giving way in its place, the wait holds one row at a time. A shorter wait moves rows that may still be under the thumb, which the tired daily user guards against. The behavioural scientist accepted this |

## Guesses

| Item | Lens that should see it | Where |
|---|---|---|
| An archived habit shows in History under "Archived" only in a period where it has a log | Product owner, Returning user, by milestone 12 | `m2-hist-many.png` |
| An imported habit that differs keeps this device's version | Senior software engineer, QA engineer, by milestone 12 | `docs/spec.md`, Export |
| The export file keeps complete protection, though a share still running when the phone locks can then fail. The release engineer suggested complete-unless-open | Security and privacy, by milestone 12 | `App/Data/ImportExport.swift`, `writeTemporaryFile` |

## What the routed lenses missed, milestone 3 stop, 19 November 2026

The milestone 3 build was routed to the senior software engineer, QA engineer, tired daily user, accessibility expert and security and privacy expert. At the stop, the other lenses found these, which the routed ones did not:

| Missed | Found by | Change to the routing table |
|---|---|---|
| The widget at AX5 cut names and overprinted its header | Apple industrial designer, typographer, colour vision and low vision | Widgets now also route to the typographer |
| The widget had no string catalog, so it read "1 more habits" | Typographer | As above |
| The widget loaded every log of every habit shown, against its memory ceiling | Performance and app size | Widgets now also route to performance and app size |
| A planned pause could be deleted with no Undo; a pause slip had its Undo off screen | UI and UX designer, human factors | None: pausing is behaviour and layout, which already route to them; the build was not tagged with layout |
| One pause change had two undos | Senior designer | None: the same tagging gap |
| The day-ahead entry kept done rows on the widget all day | Tired daily user and behavioural scientist, on a second look at the stop | None |

The tagging gap: the milestone 3 build touched layout and flows, so the layout lenses should have run before the stop. At milestone 4 the build is tagged with every area it touches.
