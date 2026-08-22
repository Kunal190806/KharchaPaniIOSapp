import AppIntents
import SwiftUI

struct LogExpenseIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Expense"
    static var description = IntentDescription("Quickly add a new expense to Kharcha Pani.")
    
    // This tells the system to open the app when this intent is run
    static var openAppWhenRun: Bool = true
    
    @MainActor
    func perform() async throws -> some IntentResult {
        // Here we can post a Notification to tell the app to open the Add Expense sheet
        NotificationCenter.default.post(name: NSNotification.Name("OpenAddExpense"), object: nil)
        return .result()
    }
}

struct KharchaPaniShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogExpenseIntent(),
            phrases: [
                "Log an expense in \(.applicationName)",
                "Add expense to \(.applicationName)"
            ],
            shortTitle: "Log Expense",
            systemImageName: "indianrupeesign"
        )
    }
}
