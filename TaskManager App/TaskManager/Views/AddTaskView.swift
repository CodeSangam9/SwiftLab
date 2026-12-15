import SwiftUI
import SwiftData

struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var category = "Personal"
    @State private var priority: TaskPriority = .medium
    @State private var recurrence: RecurrenceRule? = nil
    @State private var includeDueDate = false
    @State private var dueDate = Date.now
    @State private var errorMessage: String?

    private let categories = ["Work", "Personal", "Study"]

    private var cleanTitle: String {
        TaskRules.cleanTitle(title)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("Title", text: $title)
                        .textInputAutocapitalization(.sentences)

                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Details") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }

                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }

                    Toggle(
                        "Set due date",
                        isOn: Binding(
                            get: { includeDueDate },
                            set: { isEnabled in
                                includeDueDate = isEnabled
                                if !isEnabled {
                                    recurrence = nil
                                }
                            }
                        )
                    )

                    if includeDueDate {
                        DatePicker(
                            "Due date",
                            selection: $dueDate,
                            displayedComponents: .date
                        )

                        Picker("Repeat", selection: $recurrence) {
                            Text("Does not repeat").tag(RecurrenceRule?.none)

                            ForEach(RecurrenceRule.allCases) { rule in
                                Text(rule.rawValue).tag(Optional(rule))
                            }
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveTask)
                }
            }
        }
    }

    private func saveTask() {
        guard !cleanTitle.isEmpty else {
            errorMessage = "Please enter a task title."
            return
        }

        let task = TaskItem(
            title: cleanTitle,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            recurrence: recurrence,
            name: cleanTitle,
            dueDate: includeDueDate ? dueDate : nil,
            priority: priority
        )

        do {
            try TaskRepository(context: modelContext).add(task)
        } catch {
            errorMessage = "Could not save task: \(error.localizedDescription)"
            return
        }

        if let dueDate = task.dueDate, let reminderID = task.reminderID {
            Task {
                await TaskNotificationManager.scheduleReminder(
                    id: reminderID.uuidString,
                    title: task.title,
                    dueDate: dueDate
                )
            }
        }

        dismiss()
    }
}
