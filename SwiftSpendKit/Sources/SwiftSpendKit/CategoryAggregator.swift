import Foundation

/// Spend total for one category over some set of transactions.
public struct CategoryTotal: Identifiable, Equatable, Sendable {
    public var id: String { category }
    public let category: String
    public let total: Decimal
    public let transactionCount: Int

    public init(category: String, total: Decimal, transactionCount: Int) {
        self.category = category
        self.total = total
        self.transactionCount = transactionCount
    }

    /// Share of `grandTotal` this category represents, in the range
    /// [0, 1]. Returns 0 when `grandTotal` is zero or negative rather than
    /// dividing by zero, since "0% of nothing" is the only sane reading.
    public func fraction(ofGrandTotal grandTotal: Decimal) -> Double {
        guard grandTotal > 0 else { return 0 }
        return NSDecimalNumber(decimal: total).dividing(by: NSDecimalNumber(decimal: grandTotal)).doubleValue
    }
}

public enum CategoryAggregator {
    /// Groups transactions by category, summing amounts and counting
    /// entries per category. Results are sorted by total descending (ties
    /// broken alphabetically by category name) so the biggest spend category
    /// is always first — the order the dashboard and the donut chart rely on.
    public static func totals(for transactions: [Transaction]) -> [CategoryTotal] {
        var sums: [String: Decimal] = [:]
        var counts: [String: Int] = [:]
        for transaction in transactions {
            sums[transaction.category, default: 0] += transaction.amount
            counts[transaction.category, default: 0] += 1
        }
        return sums.map { category, total in
            CategoryTotal(category: category, total: total, transactionCount: counts[category] ?? 0)
        }
        .sorted { lhs, rhs in
            if lhs.total != rhs.total { return lhs.total > rhs.total }
            return lhs.category < rhs.category
        }
    }

    /// Sum of all transaction amounts (refunds included, so this can be
    /// less than the sum of purely-positive spend).
    public static func grandTotal(_ transactions: [Transaction]) -> Decimal {
        transactions.reduce(Decimal(0)) { $0 + $1.amount }
    }
}
