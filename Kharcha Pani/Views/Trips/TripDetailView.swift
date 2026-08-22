import SwiftUI
import SwiftData

struct TripDetailView: View {
    @Bindable var trip: Trip
    @Environment(\.modelContext) private var context
    
    @State private var selectedTab = 0
    @State private var showingAddExpense = false
    @State private var showingAddPerson = false
    @State private var newPersonName = ""
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("View", selection: $selectedTab) {
                Text("Expenses").tag(0)
                Text("Balances").tag(1)
            }
            .pickerStyle(.segmented)
            .padding()
            
            if selectedTab == 0 {
                expensesList
            } else {
                balancesList
            }
        }
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack {
                    Text(trip.name).font(.headline)
                    Text("Code: \(trip.joinCode)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(action: { showingAddExpense = true }) {
                        Label("Add Expense", systemImage: "plus")
                    }
                    Button(action: { showingAddPerson = true }) {
                        Label("Add Friend", systemImage: "person.badge.plus")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            AddSharedExpenseView(trip: trip)
        }
        .alert("Add Friend", isPresented: $showingAddPerson) {
            TextField("Name", text: $newPersonName)
            Button("Cancel", role: .cancel) { newPersonName = "" }
            Button("Add") {
                let person = Person(name: newPersonName)
                trip.participants?.append(person)
                try? context.save()
                
                // Upload to Firebase
                FirebaseSyncManager.shared.upload(trip: trip)
                
                newPersonName = ""
            }
            .disabled(newPersonName.isEmpty)
        }
    }
    
    private var expensesList: some View {
        Group {
            let expenses = (trip.expenses ?? []).sorted(by: { $0.date > $1.date })
            
            if expenses.isEmpty {
                ContentUnavailableView(
                    "No Expenses",
                    systemImage: "receipt",
                    description: Text("Add an expense to start splitting.")
                )
            } else {
                List {
                    ForEach(expenses) { expense in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(expense.title)
                                    .font(.headline)
                                Spacer()
                                Text(expense.amount, format: .currency(code: "INR"))
                                    .font(.headline)
                            }
                            Text("Paid by \(expense.paidBy?.name ?? "Unknown")")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let expense = expenses[index]
                            context.delete(expense)
                        }
                        try? context.save()
                    }
                }
            }
        }
    }
    
    private var balancesList: some View {
        Group {
            let settlements = SettlementEngine.calculateSettlements(for: trip)
            
            if (trip.participants ?? []).isEmpty {
                ContentUnavailableView(
                    "No Friends Added",
                    systemImage: "person.3",
                    description: Text("Add friends to the squad to split expenses.")
                )
            } else if settlements.isEmpty {
                ContentUnavailableView(
                    "All Settled Up",
                    systemImage: "checkmark.circle",
                    description: Text("Nobody owes anything!")
                )
            } else {
                List {
                    Section("Who owes whom?") {
                        ForEach(settlements) { settlement in
                            HStack {
                                Text(settlement.debtor.name)
                                    .bold()
                                Text("owes")
                                    .foregroundColor(.secondary)
                                Text(settlement.creditor.name)
                                    .bold()
                                Spacer()
                                Text(settlement.amount, format: .currency(code: "INR"))
                                    .foregroundColor(.red)
                                    .bold()
                            }
                        }
                    }
                }
            }
        }
    }
}
