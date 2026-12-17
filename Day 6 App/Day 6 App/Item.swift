import Foundation
import SwiftData

@Model
final class Item {
    var name: String = ""
    var timestamp: Date
    var dateOfBIrth: Date
    var category: String?

    init(
        name: String = "",
        timestamp: Date = .now,
        dateOfBirth: Date = .now,
        category: String? = nil
    ) {
        self.name = name
        self.timestamp = timestamp
        self.dateOfBIrth = dateOfBirth
        self.category = category
    }
}
