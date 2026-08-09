import Charts
import SwiftData
import SwiftSpendKit
import SwiftUI

struct DashboardView: View {
    @Query private var allRecords: [TransactionRecord]
    @Query private var budgetRecords: [CategoryBudget]

    @AppStorage("monthlyBudget") private var monthlyBudgetRaw: Double = 0
    @State private var isShareSheetPresented = false
    @State private var shareText: String = ""

    private var monthTransactions: [SwiftSpendKit.Transaction] {
        let all = allRecords.map(\.asTransaction)
        return DateRangeFilter.transactions(all, inMonthOf: Date())
    }

    private var categoryTotals: [CategoryTotal] {
        CategoryAggregator.totals(for: monthTransactions)
    }

    private var grandTotal: Decimal {
        CategoryAggregator.grandTotal(monthTransactions)
    }

    private var monthlyBudget: Decimal {
        Decimal(monthlyBudgetRaw)
    }

    private var overallStatus: BudgetStatus {
        BudgetCalculator.status(spent: grandTotal, budget: monthlyBudget)
    }

    private var categoryBudgets: [String: Decimal] {
        Dictionary(uniqueKeysWithValues: budgetRecords.map { ($0.category, $0.monthlyLimit) })
    }

    private var categoryStatuses: [String: BudgetStatus] {
        BudgetCalculator.categoryStatuses(transactions: monthTransactions, budgets: categoryBudgets)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    summaryCard
                    if !categoryTotals.isEmpty {
                        chartCard
                        categoryList
                    } else {
                        ContentUnavailableView(
                            "Nothing This Month",
                            systemImage: "chart.pie",
                            description: Text("Add a transaction to see your spending breakdown.")
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        shareText = SummaryExporter.plainTextSummary(
                            transactions: monthTransactions,
                            monthlyBudget: monthlyBudget,
                            monthLabel: Date().formatted(.dateTime.month(.wide).year())
                        )
                        isShareSheetPresented = true
                    } label: {
                        Label("Share Summary", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .shareSheet(isPresented: $isShareSheetPresented, items: [shareText])
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("This Month").font(.headline).foregroundStyle(.secondary)
            Text(currency(grandTotal)).font(.system(size: 34, weight: .bold, design: .rounded))

            if monthlyBudget > 0 {
                ProgressView(value: min(overallStatus.percentUsed, 100), total: 100)
                    .tint(overallStatus.isOverBudget ? .red : .accentColor)
                Text(overallStatus.isOverBudget
                     ? "Over budget by \(currency(-overallStatus.remaining))"
                     : "\(currency(overallStatus.remaining)) remaining of \(currency(monthlyBudget))")
                    .font(.subheadline)
                    .foregroundStyle(overallStatus.isOverBudget ? .red : .secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var chartCard: some View {
        Chart(categoryTotals) { total in
            SectorMark(angle: .value("Spent", NSDecimalNumber(decimal: max(total.total, 0)).doubleValue), innerRadius: .ratio(0.6))
                .foregroundStyle(by: .value("Category", total.category))
        }
        .frame(height: 220)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var categoryList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(categoryTotals) { total in
                let status = categoryStatuses[total.category]
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(total.category).font(.subheadline.weight(.medium))
                        Spacer()
                        Text(currency(total.total)).monospacedDigit()
                    }
                    if let status, status.budget > 0 {
                        ProgressView(value: min(status.percentUsed, 100), total: 100)
                            .tint(status.isOverBudget ? .red : .secondary)
                    }
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func currency(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: value as NSDecimalNumber) ?? "\(value)"
    }
}

#Preview {
    DashboardView()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}
