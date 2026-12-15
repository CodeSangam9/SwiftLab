import SwiftUI
import SwiftData

@main

struct SwiftData_TestApp : App {
    var body : some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Item.self)
    }
}

