import SwiftData
import SwiftUI

struct TransactionListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TransactionRecord.date, order: .reverse) private var records: [TransactionRecord]

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "No Transactions Yet",
                        systemImage: "tray",
                        description: Text("Add a transaction from the Add tab to see it here.")
                    )
                } else {
                    List {
                        ForEach(records) { record in
                            TransactionRow(record: record)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Transactions")
            .toolbar {
                if !records.isEmpty {
                    EditButton()
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(records[index])
        }
    }
}

private struct TransactionRow: View {
    let record: TransactionRecord

    private var amountText: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: record.amount as NSDecimalNumber) ?? "\(record.amount)"
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.category).font(.headline)
                if !record.note.isEmpty {
                    Text(record.note).font(.subheadline).foregroundStyle(.secondary)
                }
                Text(record.date, style: .date).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(amountText)
                .foregroundStyle(record.amount < 0 ? .green : .primary)
                .monospacedDigit()
        }
    }
}

#Preview {
    TransactionListView()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}
