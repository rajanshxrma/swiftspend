import Foundation
import SwiftData

/// Owns the app's single `ModelContainer`. Kept as a thin, explicit wrapper
/// rather than relying only on the `.modelContainer(for:)` SwiftUI view
/// modifier so an in-memory container is trivial to construct for previews
/// or future host-app tests, without dragging SwiftData into
/// `SwiftSpendKit` itself.
enum PersistenceController {
    static let schema = Schema([TransactionRecord.self, CategoryBudget.self])

    /// The container used by the running app: persisted to disk in the
    /// app's default application-support location.
    static func makeContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create the persisted ModelContainer: \(error)")
        }
    }

    /// An in-memory-only container, useful for SwiftUI previews or tests
    /// that shouldn't touch the real on-disk store.
    static func makeInMemoryContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create the in-memory ModelContainer: \(error)")
        }
    }
}
