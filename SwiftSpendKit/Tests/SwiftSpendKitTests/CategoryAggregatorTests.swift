import Foundation
import Testing
@testable import SwiftSpendKit

@Suite("CategoryAggregator")
struct CategoryAggregatorTests {
    private func t(_ amount: Decimal, _ category: String, note: String = "") -> Transaction {
        Transaction(amount: amount, category: category, date: Date(), note: note)
    }

    @Test("empty transaction list produces an empty totals list and a zero grand total")
    func emptyList() {
        #expect(CategoryAggregator.totals(for: []).isEmpty)
        #expect(CategoryAggregator.grandTotal([]) == 0)
    }

    @Test("sums amounts and counts entries per category")
    func sumsAndCounts() {
        let transactions = [
            t(10, "Food"),
            t(5, "Food"),
            t(20, "Rent"),
        ]
        let totals = CategoryAggregator.totals(for: transactions)
        let food = totals.first { $0.category == "Food" }
        let rent = totals.first { $0.category == "Rent" }

        #expect(food?.total == 15)
        #expect(food?.transactionCount == 2)
        #expect(rent?.total == 20)
        #expect(rent?.transactionCount == 1)
    }

    @Test("sorts by total descending")
    func sortsByTotalDescending() {
        let transactions = [t(5, "Small"), t(50, "Big"), t(20, "Medium")]
        let totals = CategoryAggregator.totals(for: transactions)
        #expect(totals.map(\.category) == ["Big", "Medium", "Small"])
    }

    @Test("breaks ties in total by category name ascending")
    func tieBreaksAlphabetically() {
        let transactions = [t(10, "Zoo"), t(10, "Apple"), t(10, "Mango")]
        let totals = CategoryAggregator.totals(for: transactions)
        #expect(totals.map(\.category) == ["Apple", "Mango", "Zoo"])
    }

    @Test("grand total includes refunds (negative amounts) so it can be less than pure spend")
    func grandTotalIncludesRefunds() {
        let transactions = [t(100, "Shopping"), t(-30, "Shopping")]
        #expect(CategoryAggregator.grandTotal(transactions) == 70)
    }

    @Test("a category that nets to a negative total (refund exceeds spend) still appears")
    func negativeCategoryTotalStillReported() {
        let transactions = [t(10, "Shopping"), t(-50, "Shopping")]
        let totals = CategoryAggregator.totals(for: transactions)
        #expect(totals.count == 1)
        #expect(totals[0].total == -40)
    }

    @Test("fraction(ofGrandTotal:) returns 0 when the grand total is zero")
    func fractionZeroGrandTotal() {
        let category = CategoryTotal(category: "Food", total: 10, transactionCount: 1)
        #expect(category.fraction(ofGrandTotal: 0) == 0)
    }

    @Test("fraction(ofGrandTotal:) returns 0 when the grand total is negative")
    func fractionNegativeGrandTotal() {
        let category = CategoryTotal(category: "Food", total: 10, transactionCount: 1)
        #expect(category.fraction(ofGrandTotal: -50) == 0)
    }

    @Test("fraction(ofGrandTotal:) computes the correct share for a positive grand total")
    func fractionPositiveGrandTotal() {
        let category = CategoryTotal(category: "Food", total: 25, transactionCount: 1)
        #expect(category.fraction(ofGrandTotal: 100) == 0.25)
    }
}
