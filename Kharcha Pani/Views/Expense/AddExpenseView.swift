import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @Query private var categories: [Category]
    
    @State private var amountText: String = ""
    @State private var merchant: String = ""
    @State private var date: Date = Date()
    @State private var paymentMethod: String = "UPI"
    @State private var notes: String = ""
    @State private var selectedCategory: Category?
    
    let paymentMethods = ["UPI", "Cash", "Card", "Bank Transfer", "Other"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("₹")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        
                        #if os(iOS)
                        TextField("0", text: $amountText)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.leading)
                        #else
                        TextField("0", text: $amountText)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.leading)
                        #endif
                    }
                    .padding(.vertical, 8)
                }
                
                Section {
                    TextField("Merchant (e.g. Swiggy)", text: $merchant)
                    
                    Picker("Category", selection: $selectedCategory) {
                        Text("Select Category").tag(nil as Category?)
                        ForEach(categories) { category in
                            Text(category.name).tag(category as Category?)
                        }
                    }
                    
                    DatePicker("Date", selection: $date)
                }
                
                Section("Payment Details") {
                    Picker("Payment Method", selection: $paymentMethod) {
                        ForEach(paymentMethods, id: \.self) { method in
                            Text(method).tag(method)
                        }
                    }
                    
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Add Expense")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveExpense() }
                        .bold()
                        .disabled(amountText.isEmpty || merchant.isEmpty)
                }
            }
        }
    }
    
    private func saveExpense() {
        guard let amount = Double(amountText) else { return }
        
        let transaction = Transaction(
            amount: amount,
            merchant: merchant,
            date: date,
            paymentMethod: paymentMethod,
            notes: notes,
            source: "Manual",
            category: selectedCategory
        )
        
        context.insert(transaction)
        
        // SwiftData auto-saves, but we can explicitly call try? context.save() if needed
        dismiss()
    }
}

#Preview {
    AddExpenseView()
}
