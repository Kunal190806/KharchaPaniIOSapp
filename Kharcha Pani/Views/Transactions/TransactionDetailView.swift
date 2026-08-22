import SwiftUI
import SwiftData

struct TransactionDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var transaction: Transaction
    @Query private var categories: [Category]
    
    @State private var isEditing = false
    @State private var amountText: String = ""
    @State private var showingDeleteAlert = false
    
    var body: some View {
        List {
            if isEditing {
                Section("Amount") {
                    #if os(iOS)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                    #else
                    TextField("Amount", text: $amountText)
                    #endif
                }
                
                Section("Details") {
                    TextField("Merchant", text: $transaction.merchant)
                    
                    Picker("Category", selection: $transaction.category) {
                        Text("Uncategorized").tag(nil as Category?)
                        ForEach(categories) { category in
                            Text(category.name).tag(category as Category?)
                        }
                    }
                    
                    DatePicker("Date", selection: $transaction.date)
                }
                
                Section("Additional Info") {
                    Picker("Payment Method", selection: $transaction.paymentMethod) {
                        ForEach(["UPI", "Cash", "Card", "Bank Transfer", "Other"], id: \.self) { method in
                            Text(method).tag(method)
                        }
                    }
                    TextField("Notes", text: $transaction.notes)
                }
            } else {
                Section {
                    VStack(alignment: .center, spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: transaction.category?.hexColor ?? "#808080").opacity(0.2))
                                .frame(width: 80, height: 80)
                            
                            Text(transaction.category?.icon ?? "doc.text")
                                .font(.system(size: 40))
                        }
                        
                        Text(transaction.amount, format: .currency(code: "INR"))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        
                        Text(transaction.merchant)
                            .font(.title2)
                        
                        Text(transaction.date, style: .date)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                    .listRowBackground(Color.clear)
                }
                
                Section("Details") {
                    HStack {
                        Text("Category")
                        Spacer()
                        Text(transaction.category?.name ?? "Uncategorized")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Payment Method")
                        Spacer()
                        Text(transaction.paymentMethod)
                            .foregroundColor(.secondary)
                    }
                    if !transaction.notes.isEmpty {
                        VStack(alignment: .leading) {
                            Text("Notes")
                            Text(transaction.notes)
                                .foregroundColor(.secondary)
                                .font(.subheadline)
                        }
                    }
                }
            }
            
            if !isEditing {
                Section {
                    Button(role: .destructive, action: { showingDeleteAlert = true }) {
                        HStack {
                            Spacer()
                            Text("Delete Transaction")
                            Spacer()
                        }
                    }
                }
            }
        }
        .navigationTitle(isEditing ? "Edit Expense" : "Details")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing {
                        if let newAmount = Double(amountText) {
                            transaction.amount = newAmount
                        }
                        try? context.save()
                    } else {
                        amountText = String(format: "%.2f", transaction.amount)
                    }
                    isEditing.toggle()
                }
                .bold(isEditing)
            }
        }
        .alert("Delete Transaction", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                context.delete(transaction)
                try? context.save()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this expense? This action cannot be undone.")
        }
        .onAppear {
            amountText = String(format: "%.2f", transaction.amount)
        }
    }
}
