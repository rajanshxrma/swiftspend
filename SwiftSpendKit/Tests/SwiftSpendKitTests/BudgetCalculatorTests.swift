import Foundation
import Testing
@testable import SwiftSpendKit

@Suite("BudgetCalculator")
struct BudgetCalculatorTests {
    private func t(_ amount: Decimal, _ category: String) -> Transaction {
        Transaction(amount: amount, category: category, date: Date())
    }

    @Test("remaining and isOverBudget for a normal under-budget case")
    func underBudget() {
        let status = BudgetCalculator.status(spent: 40, budget: 100)
        #expect(status.remaining == 60)
        #expect(status.isOverBudget == false)
        #expect(status.percentUsed == 40)
    }

    @Test("isOverBudget is true once spent exceeds budget, remaining goes negative")
    func overBudget() {
        let status = BudgetCalculator.status(spent: 120, budget: 100)
        #expect(status.remaining == -20)
        #expect(status.isOverBudget == true)
        #expect(status.percentUsed == 120)
    }

    @Test("spending exactly the budget is not over budget")
    func exactlyAtBudget() {
        let status = BudgetCalculator.status(spent: 100, budget: 100)
        #expect(status.isOverBudget == false)
        #expect(status.percentUsed == 100)
    }

    @Test("zero budget with zero spend reports 0 percent, not NaN")
    func zeroBudgetZeroSpend() {
        let status = BudgetCalculator.status(spent: 0, budget: 0)
        #expect(status.percentUsed == 0)
        #expect(status.isOverBudget == false)
    }

    @Test("zero budget with any spend reports 100 percent, never divides by zero")
    func zeroBudgetWithSpend() {
        let status = BudgetCalculator.status(spent: 15, budget: 0)
        #expect(status.percentUsed == 100)
        #expect(status.isOverBudget == true)
    }

    @Test("negative budget (misconfiguration) still returns a sane, finite percentage")
    func negativeBudget() {
        let zeroSpend = BudgetCalculator.status(spent: 0, budget: -50)
        #expect(zeroSpend.percentUsed == 0)

        let withSpend = BudgetCalculator.status(spent: 10, budget: -50)
        #expect(withSpend.percentUsed == 100)
        #expect(withSpend.percentUsed.isFinite)
    }

    @Test("overallStatus sums all transactions against a flat monthly budget")
    func overallStatusSumsTransactions() {
        let transactions = [t(30, "Food"), t(20, "Rent"), t(-5, "Food")]
        let status = BudgetCalculator.overallStatus(transactions: transactions, monthlyBudget: 100)
        #expect(status.spent == 45)
        #expect(status.remaining == 55)
    }

    @Test("overallStatus with an empty transaction list has zero spend")
    func overallStatusEmptyTransactions() {
        let status = BudgetCalculator.overallStatus(transactions: [], monthlyBudget: 100)
        #expect(status.spent == 0)
        #expect(status.remaining == 100)
        #expect(status.percentUsed == 0)
    }

    @Test("categoryStatuses reports a category with spend but no configured budget as budget 0, immediately over")
    func unbudgetedCategoryReportedAsOverBudget() {
        let transactions = [t(10, "Food"), t(15, "Entertainment")]
        let statuses = BudgetCalculator.categoryStatuses(transactions: transactions, budgets: ["Food": 50])

        let entertainment = statuses["Entertainment"]
        #expect(entertainment?.budget == 0)
        #expect(entertainment?.isOverBudget == true)
        #expect(entertainment?.spent == 15)
    }

    @Test("categoryStatuses reports a budgeted category with zero transactions as zero spend, not missing")
    func budgetedCategoryWithNoTransactionsStillReported() {
        let statuses = BudgetCalculator.categoryStatuses(transactions: [], budgets: ["Travel": 200])
        let travel = statuses["Travel"]
        #expect(travel != nil)
        #expect(travel?.spent == 0)
        #expect(travel?.budget == 200)
        #expect(travel?.isOverBudget == false)
    }

    @Test("categoryStatuses merges categories that have both spend and a configured budget")
    func categoryWithSpendAndBudget() {
        let transactions = [t(30, "Food"), t(20, "Food")]
        let statuses = BudgetCalculator.categoryStatuses(transactions: transactions, budgets: ["Food": 100])
        #expect(statuses.count == 1)
        #expect(statuses["Food"]?.spent == 50)
        #expect(statuses["Food"]?.budget == 100)
    }

    @Test("categoryStatuses with no transactions and no budgets returns an empty map")
    func emptyEverything() {
        let statuses = BudgetCalculator.categoryStatuses(transactions: [], budgets: [:])
        #expect(statuses.isEmpty)
    }
}
