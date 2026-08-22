import SwiftUI
import SwiftData

struct AddSharedExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    var trip: Trip
    
    @State private var title = ""
    @State private var amountString = ""
    @State private var paidBy: Person?
    
    enum SplitType: String, CaseIterable {
        case equally = "Equally"
        case exact = "Exact Amounts"
        case percentage = "Percentages"
    }
    
    @State private var splitType: SplitType = .equally
    
    // For "Equally"
    @State private var selectedParticipants: Set<UUID> = []
    
    // For "Exact Amounts" or "Percentages"
    @State private var customShares: [UUID: String] = [:]
    
    var totalAmount: Double {
        Double(amountString) ?? 0.0
    }
    
    var isValidCustomSplit: Bool {
        if splitType == .equally { return !selectedParticipants.isEmpty }
        
        let sum = customShares.values.compactMap { Double($0) }.reduce(0, +)
        
        if splitType == .exact {
            return abs(sum - totalAmount) < 0.01 && totalAmount > 0
        } else if splitType == .percentage {
            return abs(sum - 100.0) < 0.01 && totalAmount > 0
        }
        return false
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Expense Details") {
                    TextField("What was it for?", text: $title)
                    TextField("Total Amount", text: $amountString)
                        .keyboardType(.decimalPad)
                }
                
                Section("Who paid?") {
                    Picker("Paid By", selection: $paidBy) {
                        Text("Select Person").tag(nil as Person?)
                        ForEach(trip.participants ?? []) { person in
                            Text(person.name).tag(person as Person?)
                        }
                    }
                }
                
                Section("How to split?") {
                    Picker("Split Type", selection: $splitType) {
                        ForEach(SplitType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Split Details")) {
                    if splitType == .equally {
                        ForEach(trip.participants ?? []) { person in
                            Toggle(isOn: Binding(
                                get: { selectedParticipants.contains(person.id) },
                                set: { isSelected in
                                    if isSelected {
                                        selectedParticipants.insert(person.id)
                                    } else {
                                        selectedParticipants.remove(person.id)
                                    }
                                }
                            )) {
                                HStack {
                                    Text(person.name)
                                    Spacer()
                                    if selectedParticipants.contains(person.id) && totalAmount > 0 {
                                        Text(totalAmount / Double(selectedParticipants.count), format: .currency(code: "INR"))
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    } else {
                        ForEach(trip.participants ?? []) { person in
                            HStack {
                                Text(person.name)
                                Spacer()
                                TextField(splitType == .exact ? "0.00" : "0", text: Binding(
                                    get: { customShares[person.id] ?? "" },
                                    set: { customShares[person.id] = $0 }
                                ))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                                
                                if splitType == .percentage {
                                    Text("%")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Validation footer
                        let sum = customShares.values.compactMap { Double($0) }.reduce(0, +)
                        if splitType == .exact {
                            let diff = totalAmount - sum
                            if abs(diff) > 0.01 {
                                Text(diff > 0 ? "₹\(String(format: "%.2f", diff)) left to assign" : "Over by ₹\(String(format: "%.2f", -diff))")
                                    .foregroundColor(.red)
                                    .font(.footnote)
                            } else if totalAmount > 0 {
                                Text("Amounts match perfectly!")
                                    .foregroundColor(.green)
                                    .font(.footnote)
                            }
                        } else if splitType == .percentage {
                            let diff = 100.0 - sum
                            if abs(diff) > 0.01 {
                                Text("\(String(format: "%.1f", diff))% left to assign")
                                    .foregroundColor(.red)
                                    .font(.footnote)
                            } else {
                                Text("Percentages equal 100%!")
                                    .foregroundColor(.green)
                                    .font(.footnote)
                            }
                        }
                    }
                }
                
                Section {
                    Button("Save Expense") {
                        saveExpense()
                    }
                    .disabled(title.isEmpty || amountString.isEmpty || paidBy == nil || !isValidCustomSplit)
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
                }
            }
            .onAppear {
                if let participants = trip.participants {
                    selectedParticipants = Set(participants.map { $0.id })
                }
            }
        }
    }
    
    private func saveExpense() {
        guard let amount = Double(amountString), let paidBy = paidBy else { return }
        
        var finalSplitAmong: [Person] = []
        var finalExactShares: [UUID: Double]? = nil
        
        if splitType == .equally {
            finalSplitAmong = (trip.participants ?? []).filter { selectedParticipants.contains($0.id) }
        } else {
            finalSplitAmong = trip.participants ?? []
            var calculatedShares: [UUID: Double] = [:]
            
            for person in finalSplitAmong {
                let enteredValue = Double(customShares[person.id] ?? "0") ?? 0
                if enteredValue > 0 {
                    if splitType == .exact {
                        calculatedShares[person.id] = enteredValue
                    } else if splitType == .percentage {
                        calculatedShares[person.id] = amount * (enteredValue / 100.0)
                    }
                }
            }
            finalExactShares = calculatedShares
            // Update splitAmong to only include people who owe > 0
            finalSplitAmong = finalSplitAmong.filter { calculatedShares[$0.id] != nil }
        }
        
        let newExpense = SharedExpense(
            title: title,
            amount: amount,
            paidBy: paidBy,
            splitAmong: finalSplitAmong,
            exactShares: finalExactShares,
            trip: trip
        )
        
        context.insert(newExpense)
        try? context.save()
        
        // Upload to Firebase
        FirebaseSyncManager.shared.upload(trip: trip)
        
        dismiss()
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
