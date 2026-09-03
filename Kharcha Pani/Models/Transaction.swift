import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID = UUID()
    var amount: Double
    var merchant: String
    var date: Date
    var paymentMethod: String
    var notes: String
    var source: String
    var transactionReference: String?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    // Relationships
    @Relationship(inverse: \Category.transactions)
    var category: Category?
    
    @Relationship(inverse: \Tag.transactions)
    var tag: Tag?
    
    init(amount: Double, merchant: String, date: Date, paymentMethod: String, notes: String = "", source: String = "Manual", category: Category? = nil, tag: Tag? = nil, transactionReference: String? = nil) {
        self.amount = amount
        self.merchant = merchant
        self.date = date
        self.paymentMethod = paymentMethod
        self.notes = notes
        self.source = source
        self.category = category
        self.tag = tag
        self.transactionReference = transactionReference
    }
}
 