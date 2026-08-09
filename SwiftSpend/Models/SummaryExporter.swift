import Foundation
import SwiftSpendKit

/// Renders a `SwiftSpendKit`-computed dashboard into a plain-text summary
/// suitable for `ShareSheet` (Mail, Messages, Files, etc). Formatting only
/// lives here -- all the actual numbers come from `CategoryAggregator` and
/// `BudgetCalculator`, so this file never re-derives a total or a percent
/// itself.
enum SummaryExporter {
    static func plainTextSummary(
        transactions: [Transaction],
        monthlyBudget: Decimal,
        monthLabel: String
    ) -> String {
        let totals = CategoryAggregator.totals(for: transactions)
        let grandTotal = CategoryAggregator.grandTotal(transactions)
        let overall = BudgetCalculator.status(spent: grandTotal, budget: monthlyBudget)

        var lines = [
            "SwiftSpend summary -- \(monthLabel)",
            "",
            "Total spent: \(currency(grandTotal))",
        ]

        if monthlyBudget > 0 {
            lines.append("Budget: \(currency(monthlyBudget)) (\(Int(overall.percentUsed))% used)")
            lines.append(overall.isOverBudget ? "Over budget by \(currency(-overall.remaining))" : "Remaining: \(currency(overall.remaining))")
        }

        lines.append("")
        lines.append("By category:")
        for total in totals {
            lines.append("  \(total.category): \(currency(total.total)) (\(total.transactionCount) transaction\(total.transactionCount == 1 ? "" : "s"))")
        }

        return lines.joined(separator: "\n")
    }

    private static func currency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: value as NSDecimalNumber) ?? "\(value)"
    }
}
