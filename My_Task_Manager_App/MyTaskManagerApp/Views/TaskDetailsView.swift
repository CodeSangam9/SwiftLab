import SwiftUI

/// Shows and edits the details of one existing task.
struct TaskDetailsView: View {
    // @Bindable connects these form controls directly to the saved task.
    @Bindable var task: TaskItem

    var body: some View {
        Form {
            Section("Task") {
                TextField("Title", text: $task.title)
                TextField("Notes", text: $task.notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("Status and priority") {
                Toggle("Completed", isOn: $task.isCompleted)

                Picker("Priority", selection: $task.priority) {
                    ForEach(TaskPriority.allCases) { priority in
                        Text(priority.rawValue).tag(priority)
                    }
                }
            }

            Section("Due date") {
                if let dueDate = task.dueDate {
                    LabeledContent("Due date") {
                        Text(dueDate, style: .date)
                    }
                } else {
                    Text("No due date")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                LabeledContent("Created") {
                    Text(task.createdAt, style: .date)
                }
            }
        }
        .navigationTitle("Task Details")
    }
}
