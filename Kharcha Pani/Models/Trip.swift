import Foundation
import SwiftData

@Model
class Trip {
    var id: UUID = UUID()
    var name: String
    var date: Date
    
    // A unique 6-character code for friends to join this trip
    var joinCode: String
    
    var participants: [Person]? = []
    
    @Relationship(deleteRule: .cascade, inverse: \SharedExpense.trip)
    var expenses: [SharedExpense]? = []
    
    init(name: String, date: Date = .now, joinCode: String = UUID().uuidString.prefix(6).uppercased()) {
        self.name = name
        self.date = date
        self.joinCode = joinCode
    }
}
