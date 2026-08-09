import SwiftData
import SwiftSpendKit
import SwiftUI

struct AddTransactionView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var amountText: String = ""
    @State private var category: String = DefaultCategories.all[0]
    @State private var customCategory: String = ""
    @State private var isRefund: Bool = false
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var showConfirmation: Bool = false
    @State private var errorMessage: String?

    private var isCustomCategory: Bool { category == "Custom" }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                    Toggle("This is a refund / credit", isOn: $isRefund)
                }

                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(DefaultCategories.all, id: \.self) { Text($0) }
                        Text("Custom…").tag("Custom")
                    }
                    if isCustomCategory {
                        TextField("Category name", text: $customCategory)
                    }
                }

                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Note (optional)", text: $note)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Add Transaction")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                }
            }
            .alert("Saved", isPresented: $showConfirmation) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func save() {
        guard let magnitude = Decimal(string: amountText.trimmingCharacters(in: .whitespaces)), magnitude != 0 else {
            errorMessage = "Enter a valid, non-zero amount."
            return
        }
        let resolvedCategory = isCustomCategory ? customCategory.trimmingCharacters(in: .whitespaces) : category
        guard !resolvedCategory.isEmpty else {
            errorMessage = "Enter a category name."
            return
        }

        let signedAmount = isRefund ? -abs(magnitude) : abs(magnitude)
        let transaction = SwiftSpendKit.Transaction(amount: signedAmount, category: resolvedCategory, date: date, note: note)
        modelContext.insert(TransactionRecord(transaction))

        errorMessage = nil
        amountText = ""
        note = ""
        customCategory = ""
        isRefund = false
        showConfirmation = true
    }
}

#Preview {
    AddTransactionView()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}
