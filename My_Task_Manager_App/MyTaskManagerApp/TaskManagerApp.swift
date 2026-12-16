import SwiftUI
import SwiftData

/// Starts the app and makes task storage available to every screen.
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // SwiftData saves TaskItem records between app launches.
        .modelContainer(for: TaskItem.self)
    }
}
