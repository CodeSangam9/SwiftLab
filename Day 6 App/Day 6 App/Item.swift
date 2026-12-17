import Foundation
import SwiftData

@Model
final class Item {
    var name: String = ""
    var timestamp: Date
    var dateOfBIrth: Date
    
    init(name: String = "",
         timestamp: Date = .now,
         dateOfBirth: Date = .now)
    {
        self.name = name
        self.timestamp = timestamp
        self.dateOfBIrth = dateOfBirth
    }
}
