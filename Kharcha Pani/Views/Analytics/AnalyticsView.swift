import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query private var categories: [Category]
    
    @State private var selectedTimeframe: Timeframe = .thisMonth
    
    enum Timeframe: String, CaseIterable {
        case thisWeek = "This Week"
        case thisMonth = "This Month"
        case thisYear = "This Year"
        case allTime = "All Time"
    }
    
    var filteredTransactions: [Transaction] {
        let calendar = Calendar.current
        let now = Date()
        
        return transactions.filter { transaction in
            switch selectedTimeframe {
            case .thisWeek:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .weekOfYear)
            case .thisMonth:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .month)
            case .thisYear:
                return calendar.isDate(transaction.date, equalTo: now, toGranularity: .year)
            case .allTime:
                return true
            }
        }
    }
    
    var totalSpent: Double {
        filteredTransactions.reduce(0) { $0 + $1.amount }
    }
    
    var categoryTotals: [(category: Category, total: Double)] {
        let grouped = Dictionary(grouping: filteredTransactions, by: { $0.category })
        var totals: [(category: Category, total: Double)] = []
        
        for (categoryOptional, categoryTransactions) in grouped {
            if let category = categoryOptional {
                let sum = categoryTransactions.reduce(0) { $0 + $1.amount }
                totals.append((category: category, total: sum))
            }
        }
        
        return totals.sorted { $0.total > $1.total }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Timeframe", selection: $selectedTimeframe) {
                        ForEach(Timeframe.allCases, id: \.self) { timeframe in
                            Text(timeframe.rawValue).tag(timeframe)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Spent")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(totalSpent, format: .currency(code: "INR"))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                    .padding(.vertical, 8)
                }
                
                if filteredTransactions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No data for \(selectedTimeframe.rawValue)")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                    .listRowBackground(Color.clear)
                } else {
                    Section(header: Text("Spending by Category")) {
                        Chart {
                            ForEach(categoryTotals, id: \.category.id) { item in
                                BarMark(
                                    x: .value("Total", item.total),
                                    y: .value("Category", item.category.name)
                                )
                                .foregroundStyle(Color(hex: item.category.hexColor))
                                .cornerRadius(4)
                            }
                        }
                        .frame(height: max(200, CGFloat(categoryTotals.count * 40)))
                        .chartXAxis(.hidden)
                        .padding(.vertical, 8)
                    }
                    
                    Section(header: Text("Breakdown")) {
                        ForEach(categoryTotals, id: \.category.id) { item in
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: item.category.hexColor).opacity(0.2))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: item.category.icon)
                                        .foregroundColor(Color(hex: item.category.hexColor))
                                }
                                
                                Text(item.category.name)
                                    .font(.body)
                                
                                Spacer()
                                
                                VStack(alignment: .trailing) {
                                    Text(item.total, format: .currency(code: "INR"))
                                        .font(.headline)
                                    
                                    if totalSpent > 0 {
                                        let percentage = (item.total / totalSpent) * 100
                                        Text(String(format: "%.1f%%", percentage))
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Analytics")
        }
    }
}

#Preview {
    AnalyticsView()
}
