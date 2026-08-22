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
            ZStack {
                // Vibrant background gradient for iOS 27 glassmorphism feel
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header greeting
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Good morning, Kunal")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("Overview")
                                    .font(.largeTitle)
                                    .bold()
                            }
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // Main Budget Card
                        ExpenseCardView(
                            title: "Spent this month",
                            amount: monthTotal,
                            subtitle: "₹\(String(format: "%.0f", remainingBudget)) remaining"
                        )
                        .padding(.horizontal)
                        
                        // Today's Spending
                        HStack {
                            ExpenseCardView(title: "Today", amount: todayTotal)
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // Recent Transactions
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Recent")
                                    .font(.title2)
                                    .bold()
                                Spacer()
                                NavigationLink("See All", destination: TransactionsView())
                                    .font(.subheadline)
                            }
                            .padding(.horizontal)
                            
                            if recentTransactions.isEmpty {
                                Text("No kharcha yet.")
                                    .foregroundColor(.secondary)
                                    .padding()
                            } else {
                                VStack(spacing: 0) {
                                    ForEach(recentTransactions.prefix(5)) { transaction in
                                        TransactionRowView(transaction: transaction)
                                            .padding(.horizontal)
                                            .padding(.vertical, 8)
                                        
                                        if transaction != recentTransactions.prefix(5).last {
                                            Divider()
                                                .padding(.leading, 68)
                                        }
                                    }
                                }
                                .background(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .fill(.ultraThinMaterial)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .stroke(.white.opacity(0.2), lineWidth: 1)
                                )
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 10)
                        
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Kharcha Pani")
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .safeAreaInset(edge: .bottom) {
                Button(action: { showingAddExpense = true }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Expense")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.accentColor, .purple], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)
                    .shadow(color: .accentColor.opacity(0.3), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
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
