import Foundation

/// Result of comparing spend against a budget limit for some period/category.
public struct BudgetStatus: Equatable, Sendable {
    public let budget: Decimal
    public let spent: Decimal

    public init(budget: Decimal, spent: Decimal) {
        self.budget = budget
        self.spent = spent
    }

    public var remaining: Decimal { budget - spent }

    public var isOverBudget: Bool { spent > budget }

    /// Percentage of budget consumed, e.g. 42.5 for 42.5%. When `budget` is
    /// zero or negative there is no meaningful percentage, so this returns
    /// 0 if nothing was spent and 100 otherwise — it never divides by zero
    /// and never produces NaN/infinity, both of which would be a genuine
    /// bug if they reached a SwiftUI progress view.
    public var percentUsed: Double {
        guard budget > 0 else { return spent > 0 ? 100 : 0 }
        let ratio = NSDecimalNumber(decimal: spent).dividing(by: NSDecimalNumber(decimal: budget)).doubleValue
        return max(0, ratio * 100)
    }
}

public enum BudgetCalculator {
    public static func status(spent: Decimal, budget: Decimal) -> BudgetStatus {
        BudgetStatus(budget: budget, spent: spent)
    }

    /// Overall status for a flat monthly budget across all categories.
    public static func overallStatus(transactions: [Transaction], monthlyBudget: Decimal) -> BudgetStatus {
        status(spent: CategoryAggregator.grandTotal(transactions), budget: monthlyBudget)
    }

    /// Per-category status given a map of category name to that category's
    /// budget limit. Categories with spend but no configured budget are
    /// reported with a budget of 0 (and therefore `isOverBudget == true` as
    /// soon as anything is spent) rather than silently dropped, so an
    /// un-budgeted category can never hide overspending from the dashboard.
    public static func categoryStatuses(
        transactions: [Transaction],
        budgets: [String: Decimal]
    ) -> [String: BudgetStatus] {
        let totals = CategoryAggregator.totals(for: transactions)
        var result: [String: BudgetStatus] = [:]
        for total in totals {
            let budget = budgets[total.category] ?? 0
            result[total.category] = status(spent: total.total, budget: budget)
        }
        // Categories with a budget but zero transactions this period still
        // get a (0-spend) status, so "on track, nothing spent yet" is
        // distinguishable from "no budget configured at all".
        for (category, budget) in budgets where result[category] == nil {
            result[category] = status(spent: 0, budget: budget)
        }
        return result
    }
}
