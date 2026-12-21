import UIKit

/// Handles application-wide startup and scene configuration callbacks.
@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    /// Gives the app a place for any one-time startup setup.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return true
    }

    /// Supplies the configuration UIKit uses when it creates a new scene.
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    /// Releases resources that belonged only to discarded scene sessions.
    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        // Add cleanup here if the app later owns scene-specific resources.
    }
}
