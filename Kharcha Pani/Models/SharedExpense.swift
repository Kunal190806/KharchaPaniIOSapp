import Foundation
import SwiftData

@Model
class SharedExpense {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var date: Date
    
    var paidBy: Person?
    var splitAmong: [Person]? = []
    
    // Optional dictionary mapping Person ID to exact amount owed.
    // If nil or empty, the amount is split equally among `splitAmong`.
    var exactShares: [UUID: Double]?
    
    var trip: Trip?
    
    init(title: String, amount: Double, date: Date = .now, paidBy: Person? = nil, splitAmong: [Person] = [], exactShares: [UUID: Double]? = nil, trip: Trip? = nil) {
        self.title = title
        self.amount = amount
        self.date = date
        self.paidBy = paidBy
        self.splitAmong = splitAmong
        self.exactShares = exactShares
        self.trip = trip
    }
}
