import SwiftUI
import SwiftData

struct TransactionsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Transaction.date, order: .reverse) private var allTransactions: [Transaction]
    
    @State private var searchText = ""
    @State private var selectedCategory: Category?
    
    var filteredTransactions: [Transaction] {
        var filtered = allTransactions
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.merchant.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        return filtered
    }
    
    var groupedTransactions: [(String, [Transaction])] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        
        let grouped = Dictionary(grouping: filteredTransactions) { transaction -> String in
            if calendar.isDateInToday(transaction.date) {
                return "Today"
            } else if calendar.isDateInYesterday(transaction.date) {
                return "Yesterday"
            } else {
                return formatter.string(from: transaction.date)
            }
        }
        
        // Sort groups by the date of the first transaction in the group
        return grouped.sorted { lhs, rhs in
            guard let lhsDate = lhs.value.first?.date, let rhsDate = rhs.value.first?.date else { return false }
            return lhsDate > rhsDate
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.15)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if allTransactions.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("No transactions yet")
                            .font(.headline)
                        Text("Your expenses will appear here once you add them.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    List {
                        ForEach(groupedTransactions, id: \.0) { group in
                            Section(header: Text(group.0).font(.headline).foregroundColor(.primary)) {
                                ForEach(group.1) { transaction in
                                    NavigationLink(destination: TransactionDetailView(transaction: transaction)) {
                                        TransactionRowView(transaction: transaction)
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                }
                                .onDelete { indexSet in
                                    deleteTransactions(in: group.1, at: indexSet)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchText, prompt: "Search merchants...")
                }
            }
            .navigationTitle("Transactions")
        }
    }
    
    private func deleteTransactions(in group: [Transaction], at offsets: IndexSet) {
        for index in offsets {
            let transaction = group[index]
            context.delete(transaction)
        }
        try? context.save()
    }
}

#Preview {
    TransactionsView()
}
