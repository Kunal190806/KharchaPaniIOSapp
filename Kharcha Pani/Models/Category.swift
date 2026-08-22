import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID = UUID()
    var name: String
    var icon: String
    var hexColor: String
    
    var transactions: [Transaction]?
    
    init(name: String, icon: String, hexColor: String) {
        self.name = name
        self.icon = icon
        self.hexColor = hexColor
    }
}
