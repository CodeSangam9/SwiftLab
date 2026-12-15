import SwiftData

// The repository centralizes task writes so SwiftUI views don't manage storage operations directly.
@MainActor
struct TaskRepository {
    let context: ModelContext

    func add(_ task: TaskItem) throws {
        context.insert(task)
        try context.save()
    }

    func delete(_ tasks: [TaskItem]) throws {
        for task in tasks {
            context.delete(task)
        }
        try context.save()
    }
}
