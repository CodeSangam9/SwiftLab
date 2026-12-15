import Foundation

enum TaskFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case active = "Active"
    case completed = "Completed"

    var id: String { rawValue }
}

// Shared rules keep validation, filtering, and overdue decisions testable outside the views.
enum TaskRules {
    static func cleanTitle(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func matchesSearch(
        searchText: String,
        title: String,
        notes: String,
        category: String?
    ) -> Bool {
        guard !searchText.isEmpty else { return true }

        return title.localizedCaseInsensitiveContains(searchText)
            || notes.localizedCaseInsensitiveContains(searchText)
            || (category ?? "Personal").localizedCaseInsensitiveContains(searchText)
    }

    static func matchesFilter(filter: TaskFilter, isCompleted: Bool) -> Bool {
        switch filter {
        case .all:
            return true
        case .active:
            return !isCompleted
        case .completed:
            return isCompleted
        }
    }

    static func isOverdue(
        dueDate: Date?,
        isCompleted: Bool,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        guard let dueDate, !isCompleted else { return false }

        return calendar.startOfDay(for: dueDate) < calendar.startOfDay(for: now)
    }
}
