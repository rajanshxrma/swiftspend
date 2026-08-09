import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "chart.pie") }

            TransactionListView()
                .tabItem { Label("Transactions", systemImage: "list.bullet") }

            AddTransactionView()
                .tabItem { Label("Add", systemImage: "plus.circle") }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}
