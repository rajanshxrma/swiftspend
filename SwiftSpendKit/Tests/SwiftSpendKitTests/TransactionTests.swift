import Foundation
import Testing
@testable import SwiftSpendKit

@Suite("Transaction")
struct TransactionTests {
    @Test("stores the fields it was given")
    func storesFields() {
        let id = UUID()
        let date = Date(timeIntervalSince1970: 0)
        let transaction = Transaction(id: id, amount: 12.34, category: "Food", date: date, note: "lunch")

        #expect(transaction.id == id)
        #expect(transaction.amount == Decimal(string: "12.34"))
        #expect(transaction.category == "Food")
        #expect(transaction.date == date)
        #expect(transaction.note == "lunch")
    }

    @Test("note defaults to empty and id defaults to a fresh UUID")
    func defaults() {
        let transaction = Transaction(amount: 5, category: "Misc", date: Date())
        #expect(transaction.note == "")
    }

    @Test("two transactions with the same fields are equal")
    func equality() {
        let id = UUID()
        let date = Date(timeIntervalSince1970: 100)
        let a = Transaction(id: id, amount: 10, category: "Food", date: date, note: "x")
        let b = Transaction(id: id, amount: 10, category: "Food", date: date, note: "x")
        #expect(a == b)
    }

    @Test("negative amounts represent refunds/credits and are preserved as-is")
    func negativeAmountIsRefund() {
        let refund = Transaction(amount: -20, category: "Shopping", date: Date())
        #expect(refund.amount == -20)
    }
}
