import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 10000.0
    @Query private var allTransactions: [Transaction]
    
    @State private var showingExportSheet = false
    @State private var showingActionSetup = false
    @State private var exportURL: URL?
    
    @State private var tempBudgetString: String = ""
    @FocusState private var isBudgetFocused: Bool
    
    var body: some View {
        NavigationStack {
            List {
                Section("Preferences") {
                    HStack {
                        Text("Monthly Budget")
                        Spacer()
                        
                        TextField("Budget", text: $tempBudgetString)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused($isBudgetFocused)
                            .onChange(of: tempBudgetString) { oldValue, newValue in
                                if let val = Double(newValue) {
                                    monthlyBudget = val
                                }
                            }
                    }
                }
                
                Section("Data Management") {
                    Button(action: {
                        if let url = CSVExportManager.generateCSV(from: allTransactions) {
                            exportURL = url
                            showingExportSheet = true
                        }
                    }) {
                        HStack {
                            Label("Export Data to Excel (CSV)", systemImage: "arrow.down.doc.fill")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                }
                
                Section("Quick Actions") {
                    Button(action: {
                        showingActionSetup = true
                    }) {
                        HStack {
                            Label("Setup Action Button & Back Tap", systemImage: "bolt.circle.fill")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                tempBudgetString = String(format: "%.0f", monthlyBudget)
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isBudgetFocused = false
                    }
                }
            }
            .sheet(isPresented: $showingExportSheet) {
                if let url = exportURL {
                    ShareSheet(activityItems: [url])
                        .presentationDetents([.medium, .large])
                }
            }
            .sheet(isPresented: $showingActionSetup) {
                ActionSetupView(
                    onDismiss: { showingActionSetup = false },
                    isFromSettings: true
                )
            }
        }
    }
}

#Preview {
    SettingsView()
}
