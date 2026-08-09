import Foundation
import SwiftData
import SwiftSpendKit

/// The persisted, SwiftData-backed representation of a transaction. This
/// type intentionally knows nothing about budgeting or aggregation math —
/// it only exists to survive app relaunches. Every view maps it to/from the
/// pure `SwiftSpendKit.Transaction` struct before doing any calculation,
/// so `CategoryAggregator`, `DateRangeFilter`, and `BudgetCalculator` never
/// have to import SwiftData or touch a `ModelContext`. See the root
/// README's "How It Works" section for the full rationale behind this
/// split.
@Model
final class TransactionRecord {
    @Attribute(.unique) var id: UUID
    var amount: Decimal
    var category: String
    var date: Date
    var note: String

    init(id: UUID = UUID(), amount: Decimal, category: String, date: Date, note: String = "") {
        self.id = id
        self.amount = amount
        self.category = category
        self.date = date
        self.note = note
    }
}

extension TransactionRecord {
    /// Maps this persisted record into the pure value type that
    /// `SwiftSpendKit`'s functions actually operate on.
    var asTransaction: Transaction {
        Transaction(id: id, amount: amount, category: category, date: date, note: note)
    }

    /// Updates this record's fields in place from a pure `Transaction`,
    /// e.g. after editing a transaction in a form bound to the value type.
    func update(from transaction: Transaction) {
        amount = transaction.amount
        category = transaction.category
        date = transaction.date
        note = transaction.note
    }

    convenience init(_ transaction: Transaction) {
        self.init(
            id: transaction.id,
            amount: transaction.amount,
            category: transaction.category,
            date: transaction.date,
            note: transaction.note
        )
    }
}
