import SwiftUI

struct TaskDetailView: View {
    @Bindable var task: TaskItem

    var body: some View {
        Form {
            Section("Task") {
                TextField("Title", text: $task.title)
                TextField("Notes", text: $task.notes, axis: .vertical)
                    .lineLimit(3...6)

                Picker(
                    "Category",
                    selection: Binding(
                        get: { task.category ?? "Personal" },
                        set: { task.category = $0 }
                    )
                ) {
                    ForEach(["Work", "Personal", "Study"], id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
            }

            Section("Status and priority") {
                Toggle("Completed", isOn: $task.isCompleted)

                Picker("Priority", selection: $task.priority) {
                    ForEach(TaskPriority.allCases) { priority in
                        Text(priority.rawValue).tag(priority)
                    }
                }

                Picker(
                    "Repeat",
                    selection: Binding(
                        get: { task.recurrence },
                        set: { task.recurrence = $0 }
                    )
                ) {
                    Text("Does not repeat").tag(RecurrenceRule?.none)

                    ForEach(RecurrenceRule.allCases) { rule in
                        Text(rule.rawValue).tag(Optional(rule))
                    }
                }
            }

            Section("Due date") {
                Toggle(
                    "Set due date",
                    isOn: Binding(
                        get: { task.dueDate != nil },
                        set: { hasDueDate in
                            task.dueDate = hasDueDate ? (task.dueDate ?? .now) : nil
                        }
                    )
                )

                if let currentDueDate = task.dueDate {
                    DatePicker(
                        "Due date",
                        selection: Binding(
                            get: { task.dueDate ?? currentDueDate },
                            set: { task.dueDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }
            }

            Section {
                LabeledContent("Created") {
                    Text(task.createdAt, style: .date)
                }
            }
        }
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            updateReminder(for: task.dueDate)
        }
        .onChange(of: task.dueDate) { _, newDueDate in
            updateReminder(for: newDueDate)
        }
        .onChange(of: task.isCompleted) { _, isCompleted in
            if isCompleted {
                TaskNotificationManager.cancelReminder(id: task.reminderID?.uuidString)
            } else {
                updateReminder(for: task.dueDate)
            }
        }
    }

    private func updateReminder(for dueDate: Date?) {
        guard !task.isCompleted, let dueDate else {
            TaskNotificationManager.cancelReminder(id: task.reminderID?.uuidString)
            return
        }

        let reminderID = task.reminderID ?? UUID()
        task.reminderID = reminderID

        Task {
            await TaskNotificationManager.scheduleReminder(
                id: reminderID.uuidString,
                title: task.title,
                dueDate: dueDate
            )
        }
    }
}
