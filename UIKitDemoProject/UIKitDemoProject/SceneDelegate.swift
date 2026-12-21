import UIKit

/// Coordinates the lifecycle of the app's window scene.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    /// UIKit connects the storyboard-created window to the active scene.
    var window: UIWindow?

    /// Called when UIKit connects a scene; the storyboard supplies this app's window and root controller.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard scene is UIWindowScene else {
            return
        }
    }

    /// Releases temporary resources when this scene disconnects.
    func sceneDidDisconnect(_ scene: UIScene) {}

    /// Called when the scene becomes active and can receive user interaction.
    func sceneDidBecomeActive(_ scene: UIScene) {}

    /// Called before the scene becomes inactive, such as during an interruption.
    func sceneWillResignActive(_ scene: UIScene) {}

    /// Called as the scene moves from the background toward the foreground.
    func sceneWillEnterForeground(_ scene: UIScene) {}

    /// Called as the scene moves to the background; save scene state here if needed.
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
