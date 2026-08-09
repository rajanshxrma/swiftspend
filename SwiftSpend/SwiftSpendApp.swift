import SwiftData
import SwiftUI

@main
struct SwiftSpendApp: App {
    let container: ModelContainer = PersistenceController.makeContainer()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
