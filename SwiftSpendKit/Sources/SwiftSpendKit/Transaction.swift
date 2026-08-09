import Foundation

/// A single expense or refund. This is the pure domain value type used by
/// every calculation in the package — deliberately independent of any
/// persistence framework (SwiftData, Core Data, etc). The app layer maps its
/// SwiftData `@Model` records into this struct before handing them to any
/// function here, so the math can be tested without booting a simulator or
/// standing up a SwiftData `ModelContainer`. See the README "How It Works"
/// section for the full rationale.
public struct Transaction: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    /// Magnitude of the transaction. Positive values are spend, negative
    /// values are refunds/credits against a category (e.g. a returned item).
    public var amount: Decimal
    public var category: String
    public var date: Date
    public var note: String

    public init(
        id: UUID = UUID(),
        amount: Decimal,
        category: String,
        date: Date,
        note: String = ""
    ) {
        self.id = id
        self.amount = amount
        self.category = category
        self.date = date
        self.note = note
    }
}
