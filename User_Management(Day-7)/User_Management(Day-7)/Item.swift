import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}

import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: Int
    var name: String
    var active: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, active
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        active = try container.decodeIfPresent(Bool.self, forKey: .active) ?? true
    }

    init(id: Int, name: String, active: Bool) {
        self.id = id
        self.name = name
        self.active = active
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(active, forKey: .active)
    }
}

struct UserPayload: Encodable {
    let name: String
    let active: Bool
}
