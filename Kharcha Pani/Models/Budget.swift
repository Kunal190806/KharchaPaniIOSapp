import Foundation
import SwiftData

@Model
final class Budget {
    var id: UUID = UUID()
    var amount: Double
    var isOverall: Bool
    
    // If not overall, it belongs to a category
    var category: Category?
    
    // Optional period identifiers like "2026-08" or just global budget limits
    var monthYearString: String?
    
    init(amount: Double, isOverall: Bool = true, category: Category? = nil, monthYearString: String? = nil) {
        self.amount = amount
        self.isOverall = isOverall
        self.category = category
        self.monthYearString = monthYearString
    }
}
