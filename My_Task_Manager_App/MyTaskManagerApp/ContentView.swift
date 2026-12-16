import SwiftUI
import SwiftData

/// Shows the saved tasks and lets the user search, filter, add, and delete.
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    // @Query loads saved tasks and refreshes this list when data changes.
    @Query(sort: \TaskItem.createdAt, order: .reverse)
    private var tasks: [TaskItem]

    @State private var searchText = ""
    @State private var selectedFilter: TaskFilter = .all
    @State private var showingAddTask = false

    /// Keeps tasks that match both the search text and selected status.
    private var visibleTasks: [TaskItem] {
        tasks.filter { task in
            let matchesSearch = searchText.isEmpty
                || task.title.localizedCaseInsensitiveContains(searchText)
                || task.notes.localizedCaseInsensitiveContains(searchText)

            let matchesFilter: Bool
            switch selectedFilter {
            case .all:
                matchesFilter = true
            case .active:
                matchesFilter = !task.isCompleted
            case .completed:
                matchesFilter = task.isCompleted
            }

            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(TaskFilter.allCases) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if visibleTasks.isEmpty {
                    ContentUnavailableView(
                        "No Tasks",
                        systemImage: "checklist",
                        description: Text("Add a task or change your search or filter.")
                    )
                } else {
                    List {
                        ForEach(visibleTasks) { task in
                            NavigationLink {
                                TaskDetailsView(task: task)
                            } label: {
                                TaskRowView(task: task)
                            }
                        }
                        .onDelete(perform: deleteTasks)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("My Tasks")
            .searchable(text: $searchText, prompt: "Search title or notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Label("Add Task", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView()
            }
        }
    }

    /// Deletes the rows currently shown in the list.
    private func deleteTasks(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(visibleTasks[index])
        }
    }
}

/// The status choices shown above the task list.
private enum TaskFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case completed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .active: "Active"
        case .completed: "Completed"
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TaskItem.self, inMemory: true)
}
