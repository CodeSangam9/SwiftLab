import Foundation
import SwiftData

@Model
class Item {
    var timestamp : Date
    
    init(timestamp : Date = .now) {
        self.timestamp = timestamp
    }
}

