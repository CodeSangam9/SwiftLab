import Foundation
import SwiftData

enum TaskPriority: String, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"

    var id: String { rawValue }
}

enum RecurrenceRule: String, CaseIterable, Identifiable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    var id: String { rawValue }

    func nextDate(after date: Date) -> Date? {
        let component: Calendar.Component

        switch self {
        case .daily:
            component = .day
        case .weekly:
            component = .weekOfYear
        case .monthly:
            component = .month
        }

        return Calendar.current.date(byAdding: component, value: 1, to: date)
    }
}

@Model
final class TaskItem {
    var title: String = ""
    var notes: String = ""

    // Optional new fields let SwiftData migrate older tasks without losing their saved data.
    var category: String?
    var recurrenceRaw: String?
    var reminderID: UUID?

    var name: String = ""
    var createdAt: Date = Date.now
    var dueDate: Date?
    var isCompleted: Bool = false
    var priorityRaw: String = "Medium"

    init(
        title: String,
        notes: String = "",
        category: String? = "Personal",
        recurrence: RecurrenceRule? = nil,
        reminderID: UUID? = UUID(),
        name: String,
        createdAt: Date = .now,
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: TaskPriority = .medium
    ) {
        self.title = title
        self.notes = notes
        self.category = category
        self.recurrenceRaw = recurrence?.rawValue
        self.reminderID = reminderID
        self.name = name
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priorityRaw = priority.rawValue
    }

    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var recurrence: RecurrenceRule? {
        get {
            guard let recurrenceRaw else { return nil }
            return RecurrenceRule(rawValue: recurrenceRaw)
        }
        set {
            recurrenceRaw = newValue?.rawValue
        }
    }
}
