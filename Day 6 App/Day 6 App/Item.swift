//
//  Item.swift
//  Day 6 App
//
//  Created by Sangam Bhure on 17/12/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
