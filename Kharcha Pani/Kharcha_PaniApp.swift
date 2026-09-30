import SwiftUI
import SwiftData
import FirebaseCore

@main
struct KharchaPaniApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Transaction.self,
            Category.self,
            Tag.self,
            Budget.self,
            Trip.self,
            Person.self,
            SharedExpense.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
                    .onAppear {
                        seedInitialData(context: sharedModelContainer.mainContext)
                    }
            } else {
                OnboardingView()
            }
        }
        .modelContainer(sharedModelContainer)
    }
    
    private func seedInitialData(context: ModelContext) {
        // Only seed if no categories exist
        let descriptor = FetchDescriptor<Category>()
        let existingCategories = (try? context.fetch(descriptor)) ?? []
        
        if existingCategories.isEmpty {
            let defaultCategories = [
                Category(name: "Food & Dining", icon: "fork.knife", hexColor: "#FF9500"),
                Category(name: "Travelling", icon: "car.fill", hexColor: "#007AFF"),
                Category(name: "Metro", icon: "tram.fill", hexColor: "#00C7BE"),
                Category(name: "Groceries", icon: "cart.fill", hexColor: "#34C759"),
                Category(name: "Shopping", icon: "bag.fill", hexColor: "#FF2D55"),
                Category(name: "Bills & Utilities", icon: "doc.text.fill", hexColor: "#5856D6"),
                Category(name: "Entertainment", icon: "tv.fill", hexColor: "#AF52DE"),
                Category(name: "Education", icon: "book.fill", hexColor: "#FFCC00"),
                Category(name: "Health", icon: "heart.fill", hexColor: "#FF3B30"),
                Category(name: "Subscriptions", icon: "play.square.fill", hexColor: "#FF2D55"),
                Category(name: "Other", icon: "square.grid.2x2.fill", hexColor: "#8E8E93")
            ]
            
            for category in defaultCategories {
                context.insert(category)
            }
            
            try? context.save()
        }
    }
}
