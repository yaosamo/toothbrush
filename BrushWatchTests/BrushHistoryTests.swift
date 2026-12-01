import Foundation
import Testing
@testable import BrushWatch

struct BrushHistoryTests {
    var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/Los_Angeles")!; return c }()
    func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int = 0) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    @Test func morningIsBeforeTwoPM() {
        var h = BrushHistory(log: [at(2026, 12, 1, 7), at(2026, 12, 2, 13, 59), at(2026, 12, 3, 14, 0), at(2026, 12, 3, 21)])
        h.calendar = cal
        #expect(h.day(at(2026, 12, 1, 12)) == BrushDay(morning: true, night: false))
        #expect(h.day(at(2026, 12, 2, 12)) == BrushDay(morning: true, night: false))
        #expect(h.day(at(2026, 12, 3, 12)) == BrushDay(morning: false, night: true), "2 pm counts as night")
        #expect(!h.day(at(2026, 12, 4, 12)).morning)
    }

    @Test func bothAndMonthTotals() {
        var h = BrushHistory(log: [at(2026, 12, 1, 8), at(2026, 12, 1, 20), at(2026, 12, 2, 8), at(2026, 12, 2, 9), at(2026, 11, 30, 20)])
        h.calendar = cal
        #expect(h.day(at(2026, 12, 1, 0)).both)
        #expect(!h.day(at(2026, 12, 2, 0)).both)
        let t = h.monthTotals(at(2026, 12, 15, 12))
        #expect(t.mornings == 2 && t.nights == 1, "twice in one morning counts once; November doesn't count")
    }
}
