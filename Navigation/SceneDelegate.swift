import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var appCoordinator: AppCoordinator?
    private var appConfiguration: AppConfiguration?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        if let configuration = AppConfiguration.allCases.randomElement() {
            appConfiguration = configuration

            if let url = configuration.url {
                NetworkService().request(url: url) { _ in }
            }
        }

        let window = UIWindow(windowScene: windowScene)
        self.window = window
        ThemeManager.shared.applyTheme(to: window)

        let coordinator = AppCoordinator(window: window)
        appCoordinator = coordinator
        coordinator.start()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        do {
            try CheckerService().signOut()
        } catch {
            print("[Firebase] Sign out error: \(error.localizedDescription)")
        }
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
    }
}
