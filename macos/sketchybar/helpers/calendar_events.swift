// Prints the rest of today's meetings (and anything in the next HOURS, default 12) from the
// macOS calendar store, which the Outlook / Exchange account in Internet Accounts syncs into.
// One tab-separated line per event, sorted by start:
//   start_epoch  end_epoch  title  join_url  calendar
// Skips all-day events, blocks of 12 hours or more (OOO), cancelled events and ones you declined. join_url is the first
// Teams / Zoom / Meet link found in the URL, location or notes, or "-".
//
// Build: helpers/build.sh. The binary embeds an Info.plist so macOS can ask for calendar access
// (the first run from SketchyBar shows the prompt; System Settings > Privacy > Calendars).
import EventKit
import Foundation

let hours = Double(CommandLine.arguments.dropFirst().first ?? "") ?? 12
let store = EKEventStore()
let done = DispatchSemaphore(value: 0)
var granted = false
store.requestFullAccessToEvents { ok, _ in granted = ok; done.signal() }
done.wait()
guard granted else {
    FileHandle.standardError.write("no calendar access\n".data(using: .utf8)!)
    exit(2)
}

let now = Date()
let endOfDay = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: now)!
let until = max(endOfDay, now.addingTimeInterval(hours * 3600))
let events = store.events(matching: store.predicateForEvents(withStart: now, end: until, calendars: nil))

let linkPattern = try! NSRegularExpression(
    pattern: #"https://[^\s<>"]*(teams\.microsoft\.com/l/meetup-join|zoom\.us/j/|meet\.google\.com/)[^\s<>"]*"#)
func joinURL(_ e: EKEvent) -> String {
    for text in [e.url?.absoluteString, e.location, e.notes].compactMap({ $0 }) {
        let range = NSRange(text.startIndex..., in: text)
        if let m = linkPattern.firstMatch(in: text, range: range), let r = Range(m.range, in: text) {
            return String(text[r])
        }
    }
    return "-"
}
func clean(_ s: String?) -> String {
    (s ?? "").replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ")
}

for e in events.sorted(by: { $0.startDate < $1.startDate }) {
    if e.isAllDay || e.status == .canceled || e.endDate <= now { continue }
    if e.endDate.timeIntervalSince(e.startDate) >= 12 * 3600 { continue }  // OOO and other blocks
    if let me = e.attendees?.first(where: { $0.isCurrentUser }), me.participantStatus == .declined { continue }
    print([String(Int(e.startDate.timeIntervalSince1970)), String(Int(e.endDate.timeIntervalSince1970)),
           clean(e.title), joinURL(e), clean(e.calendar.title)].joined(separator: "\t"))
}
