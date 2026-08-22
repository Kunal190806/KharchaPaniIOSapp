import Foundation
import SwiftData

@Model
class Person {
    var id: UUID = UUID()
    var name: String
    
    @Relationship(inverse: \Trip.participants)
    var trips: [Trip]? = []
    
    init(name: String) {
        self.name = name
    }
}
