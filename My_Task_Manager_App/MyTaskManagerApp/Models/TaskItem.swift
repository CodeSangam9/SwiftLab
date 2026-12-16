import Foundation
import SwiftData

/// One task saved in the app's local SwiftData database.
@Model
final class TaskItem {
    var title: String
    var notes: String
    var createdAt: Date
    var dueDate: Date?
    var isCompleted: Bool

    // Store the priority as text so SwiftData can persist it simply.
    var priorityRaw: String

    /// Creates a task and supplies sensible defaults for optional details.
    init(
        title: String,
        notes: String = "",
        createdAt: Date = .now,
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: TaskPriority = .medium
    ) {
        self.title = title
        self.notes = notes
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priorityRaw = priority.rawValue
    }

    /// Converts the saved text value into a priority the UI can use.
    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }
}
