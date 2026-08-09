import Foundation

public enum DateRangeFilter {
    /// Transactions whose `date` falls within `range`, inclusive on both ends.
    public static func transactions(_ transactions: [Transaction], in range: ClosedRange<Date>) -> [Transaction] {
        transactions.filter { range.contains($0.date) }
    }

    /// The inclusive `[start, end]` range spanning the calendar month that
    /// contains `date`, in `calendar`. `end` is the last instant of the last
    /// day of the month (23:59:59.999...), not midnight of the first day of
    /// the next month, so a transaction dated any time on the last day is
    /// included by `transactions(_:in:)` above.
    public static func monthRange(containing date: Date, calendar: Calendar = .current) -> ClosedRange<Date>? {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return nil }
        // dateInterval(of:.month:) returns [start, end) — end is midnight of
        // the *next* month. Pull it back by one second to make an inclusive
        // upper bound that still falls on the last calendar day.
        let inclusiveEnd = interval.end.addingTimeInterval(-1)
        guard interval.start <= inclusiveEnd else { return nil }
        return interval.start...inclusiveEnd
    }

    /// Convenience: transactions falling in the same calendar month as `date`.
    public static func transactions(
        _ transactions: [Transaction],
        inMonthOf date: Date,
        calendar: Calendar = .current
    ) -> [Transaction] {
        guard let range = monthRange(containing: date, calendar: calendar) else { return [] }
        return self.transactions(transactions, in: range)
    }
}
