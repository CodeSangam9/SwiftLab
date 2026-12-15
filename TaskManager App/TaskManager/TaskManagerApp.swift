import SwiftUI
import SwiftData

@main
struct TaskManagerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // The model container uses the configured iCloud entitlement for automatic SwiftData sync.
        .modelContainer(for: TaskItem.self)
    }
}
