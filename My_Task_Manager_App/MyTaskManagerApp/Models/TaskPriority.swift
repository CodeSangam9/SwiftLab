import Foundation

/// The three priority choices a task can have.
enum TaskPriority: String, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    // SwiftUI uses this value to identify each choice in a Picker.
    var id: String { rawValue }
}
