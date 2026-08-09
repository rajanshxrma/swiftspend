import Foundation
import Testing
@testable import SwiftSpendKit

@Suite("DateRangeFilter")
struct DateRangeFilterTests {
    // Fixed UTC calendar so the test is deterministic regardless of the
    // machine's local timezone.
    private var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, minute: Int = 0, second: Int = 0) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        return utcCalendar.date(from: components)!
    }

    @Test("transactions(_:in:) includes both endpoints of a closed range")
    func inclusiveOnBothEnds() {
        let start = date(2026, 3, 1, hour: 0, minute: 0, second: 0)
        let end = date(2026, 3, 31, hour: 23, minute: 59, second: 59)
        let inside = Transaction(amount: 1, category: "Food", date: date(2026, 3, 15))
        let onStart = Transaction(amount: 1, category: "Food", date: start)
        let onEnd = Transaction(amount: 1, category: "Food", date: end)
        let before = Transaction(amount: 1, category: "Food", date: date(2026, 2, 28))
        let after = Transaction(amount: 1, category: "Food", date: date(2026, 4, 1))

        let result = DateRangeFilter.transactions([inside, onStart, onEnd, before, after], in: start...end)

        #expect(result.contains(inside))
        #expect(result.contains(onStart))
        #expect(result.contains(onEnd))
        #expect(!result.contains(before))
        #expect(!result.contains(after))
        #expect(result.count == 3)
    }

    @Test("monthRange(containing:) spans midnight of day 1 to the last instant of the last day")
    func monthRangeSpansWholeMonth() {
        let range = DateRangeFilter.monthRange(containing: date(2026, 2, 10), calendar: utcCalendar)
        let expectedStart = date(2026, 2, 1, hour: 0, minute: 0, second: 0)

        #expect(range?.lowerBound == expectedStart)

        // 2026 is not a leap year, so February has 28 days. The inclusive
        // end must land in February, not spill into March 1st.
        let endComponents = utcCalendar.dateComponents([.year, .month, .day], from: range!.upperBound)
        #expect(endComponents.month == 2)
        #expect(endComponents.day == 28)
    }

    @Test("monthRange handles a leap-year February correctly")
    func monthRangeLeapYearFebruary() {
        let range = DateRangeFilter.monthRange(containing: date(2028, 2, 10), calendar: utcCalendar)
        let endComponents = utcCalendar.dateComponents([.year, .month, .day], from: range!.upperBound)
        #expect(endComponents.month == 2)
        #expect(endComponents.day == 29)
    }

    @Test("a transaction dated on the last calendar day of the month is included by transactions(inMonthOf:)")
    func lastDayOfMonthIncluded() {
        // Late in the day on the last day of the month -- this is exactly the
        // case the doc comment on monthRange calls out: it must NOT be
        // excluded by an exclusive midnight-of-next-month upper bound.
        let lastMoment = date(2026, 4, 30, hour: 23, minute: 45, second: 0)
        let transaction = Transaction(amount: 42, category: "Food", date: lastMoment)
        let anchor = date(2026, 4, 15)

        let result = DateRangeFilter.transactions([transaction], inMonthOf: anchor, calendar: utcCalendar)
        #expect(result == [transaction])
    }

    @Test("a transaction dated at the first instant of the next month is excluded")
    func firstMomentOfNextMonthExcluded() {
        let firstMomentNextMonth = date(2026, 5, 1, hour: 0, minute: 0, second: 0)
        let transaction = Transaction(amount: 42, category: "Food", date: firstMomentNextMonth)
        let anchor = date(2026, 4, 15)

        let result = DateRangeFilter.transactions([transaction], inMonthOf: anchor, calendar: utcCalendar)
        #expect(result.isEmpty)
    }

    @Test("transactions(inMonthOf:) returns an empty array for an empty input list")
    func emptyInputList() {
        let result = DateRangeFilter.transactions([], inMonthOf: date(2026, 4, 15), calendar: utcCalendar)
        #expect(result.isEmpty)
    }

    @Test("transactions from a different month are excluded from transactions(inMonthOf:)")
    func excludesOtherMonths() {
        let january = Transaction(amount: 1, category: "Food", date: date(2026, 1, 15))
        let march = Transaction(amount: 1, category: "Food", date: date(2026, 3, 15))
        let result = DateRangeFilter.transactions([january, march], inMonthOf: date(2026, 2, 10), calendar: utcCalendar)
        #expect(result.isEmpty)
    }
}
