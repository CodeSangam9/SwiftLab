import SwiftUI
import SwiftData

/// Collects task details and saves a new task.
struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // @State stores values the user is currently entering in this form.
    @State private var title = ""
    @State private var notes = ""
    @State private var priority: TaskPriority = .medium
    @State private var includeDueDate = false
    @State private var dueDate = Date.now

    /// Removes extra spaces so a blank-looking title can't be saved.
    private var cleanTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("Title", text: $title)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Details") {
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }

                    Toggle("Set due date", isOn: $includeDueDate)

                    if includeDueDate {
                        DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveTask)
                        .disabled(cleanTitle.isEmpty)
                }
            }
        }
    }

    /// Checks the title, creates the model, saves it, then closes the form.
    private func saveTask() {
        guard !cleanTitle.isEmpty else { return }

        let task = TaskItem(
            title: cleanTitle,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: includeDueDate ? dueDate : nil,
            priority: priority
        )

        modelContext.insert(task)
        dismiss()
    }
}
