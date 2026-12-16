import SwiftUI

/// Displays one task and provides a button to change its completion status.
struct TaskRowView: View {
    // @Bindable lets the button update properties on this saved model.
    @Bindable var task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Button {
                task.isCompleted.toggle()
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
                    .accessibilityLabel(task.isCompleted ? "Mark incomplete" : "Mark complete")
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)

                HStack(spacing: 8) {
                    Text(task.priority.rawValue)

                    if let dueDate = task.dueDate {
                        Text(dueDate, style: .date)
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
}
