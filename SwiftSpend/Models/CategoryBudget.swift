import Foundation
import SwiftData

/// A persisted per-category monthly budget limit. Kept as its own small
/// model rather than a field on `TransactionRecord` because a budget is a
/// standing configuration value, not tied to any single transaction, and a
/// category can have a budget with zero transactions against it this month.
@Model
final class CategoryBudget {
    @Attribute(.unique) var category: String
    var monthlyLimit: Decimal

    init(category: String, monthlyLimit: Decimal) {
        self.category = category
        self.monthlyLimit = monthlyLimit
    }
}

/// Common starting categories offered in the add-transaction picker. Users
/// are free to type any other category name; this list is just a
/// convenience, not an enum, so `SwiftSpendKit`'s `String`-keyed category
/// model never needs to change to support a new one.
enum DefaultCategories {
    static let all = ["Food", "Rent", "Transport", "Shopping", "Entertainment", "Utilities", "Health", "Other"]
}
