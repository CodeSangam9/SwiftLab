import SwiftUI
import SwiftData

struct TaskRowView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Button(action: toggleCompletion) {
                Image(systemName: task.isCompleted
                      ? "checkmark.circle.fill"
                      : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
                    .accessibilityLabel(
                        task.isCompleted ? "Mark incomplete" : "Mark complete"
                    )
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 5) {
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                HStack(spacing: 8) {
                    Text(task.category ?? "Personal")
                    Text(task.priority.rawValue)

                    if let dueDate = task.dueDate {
                        Text(dueDate, style: .date)
                    }

                    if TaskRules.isOverdue(
                        dueDate: task.dueDate,
                        isCompleted: task.isCompleted
                    ) {
                        Text("Overdue")
                            .foregroundStyle(.red)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private func toggleCompletion() {
        if task.isCompleted {
            task.isCompleted = false

            if let dueDate = task.dueDate, let reminderID = task.reminderID {
                Task {
                    await TaskNotificationManager.scheduleReminder(
                        id: reminderID.uuidString,
                        title: task.title,
                        dueDate: dueDate
                    )
                }
            }
            return
        }

        task.isCompleted = true
        TaskNotificationManager.cancelReminder(id: task.reminderID?.uuidString)

        guard let recurrence = task.recurrence,
              let dueDate = task.dueDate,
              let nextDueDate = recurrence.nextDate(after: dueDate) else {
            return
        }

        let nextTask = TaskItem(
            title: task.title,
            notes: task.notes,
            category: task.category ?? "Personal",
            recurrence: recurrence,
            name: task.name,
            dueDate: nextDueDate,
            priority: task.priority
        )
        modelContext.insert(nextTask)

        if let reminderID = nextTask.reminderID {
            Task {
                await TaskNotificationManager.scheduleReminder(
                    id: reminderID.uuidString,
                    title: nextTask.title,
                    dueDate: nextDueDate
                )
            }
        }
    }
}
