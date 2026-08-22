import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var recentTransactions: [Transaction]
    @State private var showingAddExpense = false
    
    // For a real app, these would be computed dynamically from a ViewModel based on the @Query
    var monthTotal: Double {
        recentTransactions.reduce(0) { $0 + $1.amount }
    }
    
    var todayTotal: Double {
        let calendar = Calendar.current
        return recentTransactions.filter { calendar.isDateInToday($0.date) }.reduce(0) { $0 + $1.amount }
    }
    
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 10000.0

    var remainingBudget: Double {
        return max(monthlyBudget - monthTotal, 0)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Good morning, Kunal")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("Overview")
                            .font(.largeTitle)
                            .bold()
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Spent this month")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("₹\(String(format: "%.0f", monthTotal))")
                                .font(.title)
                                .bold()
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("Remaining")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("₹\(String(format: "%.0f", remainingBudget))")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(remainingBudget > 0 ? .green : .red)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section {
                    HStack {
                        Text("Today")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("₹\(String(format: "%.0f", todayTotal))")
                            .bold()
                    }
                }
                
                Section(header: Text("Recent Kharcha")) {
                    if recentTransactions.isEmpty {
                        Text("No expenses yet.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(recentTransactions.prefix(5)) { transaction in
                            TransactionRowView(transaction: transaction)
                        }
                        
                        NavigationLink(destination: TransactionsView()) {
                            Text("See All Activity")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Kharcha Pani")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddExpense = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenAddExpense"))) { _ in
                showingAddExpense = true
            }
        }
    }
}

#Preview {
    DashboardView()
}
