import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TaskItem.createdAt, order: .reverse)
    private var tasks: [TaskItem]

    private var sortedTasks: [TaskItem] {
        tasks.sorted { first, second in
            switch (first.dueDate, second.dueDate) {
            case let (firstDate?, secondDate?):
                return firstDate < secondDate
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                return first.createdAt > second.createdAt
            }
        }
    }

    @State private var searchText = ""
    @State private var selectedFilter: TaskFilter = .all
    @State private var showingAddTask = false
    @State private var tasksToDelete: [TaskItem] = []

    private var completedCount: Int {
        tasks.filter(\.isCompleted).count
    }

    private var activeCount: Int {
        tasks.filter { !$0.isCompleted }.count
    }

    private var overdueCount: Int {
        tasks.filter {
            TaskRules.isOverdue(dueDate: $0.dueDate, isCompleted: $0.isCompleted)
        }.count
    }

    private var visibleTasks: [TaskItem] {
        sortedTasks.filter { task in
            let matchesSearch = TaskRules.matchesSearch(
                searchText: searchText,
                title: task.title,
                notes: task.notes,
                category: task.category
            )

            let matchesFilter = TaskRules.matchesFilter(
                filter: selectedFilter,
                isCompleted: task.isCompleted
            )

            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                DashboardView(
                    allCount: tasks.count,
                    activeCount: activeCount,
                    completedCount: completedCount,
                    overdueCount: overdueCount
                )

                Picker("Filter", selection: $selectedFilter) {
                    ForEach(TaskFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if visibleTasks.isEmpty {
                    ContentUnavailableView(
                        searchText.isEmpty ? "No Tasks" : "No Matching Tasks",
                        systemImage: "checklist",
                        description: Text(
                            searchText.isEmpty
                            ? "Tap Add Task to create your first task."
                            : "Try a different search or filter."
                        )
                    )
                } else {
                    List {
                        ForEach(visibleTasks) { task in
                            NavigationLink {
                                TaskDetailView(task: task)
                            } label: {
                                TaskRowView(task: task)
                            }
                        }
                        .onDelete(perform: requestTaskDeletion)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("My Tasks")
            .searchable(
                text: $searchText,
                prompt: "Search title, notes, or category"
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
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
            .confirmationDialog(
                tasksToDelete.count == 1 ? "Delete this task?" : "Delete these tasks?",
                isPresented: Binding(
                    get: { !tasksToDelete.isEmpty },
                    set: { isPresented in
                        if !isPresented {
                            tasksToDelete = []
                        }
                    }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    for task in tasksToDelete {
                        TaskNotificationManager.cancelReminder(
                            id: task.reminderID?.uuidString
                        )
                    }

                    do {
                        try TaskRepository(context: modelContext).delete(tasksToDelete)
                    } catch {
                        print("Could not delete tasks: \(error.localizedDescription)")
                    }
                    tasksToDelete = []
                }

                Button("Cancel", role: .cancel) {
                    tasksToDelete = []
                }
            }
        }
    }

    private func requestTaskDeletion(at offsets: IndexSet) {
        tasksToDelete = offsets.map { visibleTasks[$0] }
    }
}

private struct DashboardView: View {
    let allCount: Int
    let activeCount: Int
    let completedCount: Int
    let overdueCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dashboard")
                .font(.headline)

            HStack {
                Label("\(allCount) All", systemImage: "list.bullet")
                Spacer()
                Label("\(activeCount) Active", systemImage: "circle")
            }

            HStack {
                Label("\(completedCount) Completed", systemImage: "checkmark.circle")
                Spacer()
                Label("\(overdueCount) Overdue", systemImage: "exclamationmark.circle")
            }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .padding(.horizontal)
        .padding(.top, 8)
    }
}
