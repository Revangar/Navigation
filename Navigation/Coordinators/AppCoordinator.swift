import UIKit

final class AppCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    private let window: UIWindow

    init(window: UIWindow) {
        self.window = window
    }

    func start() {
        // IOSDT 2.7 continues the Chuck Norris Realm app from assignment 2.3.
        // The Core Data implementation from 2.4-2.6 remains in the project.
        let quotesCoordinator = QuotesCoordinator()
        let postsCoordinator = CoreDataPostsCoordinator(
            repository: CoreDataPostRepository()
        )
        let profileNavigationController = UINavigationController()
        profileNavigationController.tabBarItem = UITabBarItem(
            title: L10n.tr("nav.profile"),
            image: UIImage(systemName: "person.crop.circle"),
            tag: 4
        )
        let profileCoordinator = ProfileCoordinator(
            navigationController: profileNavigationController
        )
        childCoordinators = [quotesCoordinator, postsCoordinator, profileCoordinator]

        quotesCoordinator.start()
        postsCoordinator.start()
        profileCoordinator.start()
        // The Feed tab exposes the likes used by the pluralization task.
        // The Profile tab exposes Login/Profile/Photos so the theme requirements
        // can be exercised directly from the running application.
        quotesCoordinator.tabBarController.viewControllers =
            (quotesCoordinator.tabBarController.viewControllers ?? []) +
            [postsCoordinator.feedNavigationController, profileNavigationController]

        window.rootViewController = quotesCoordinator.tabBarController
        window.makeKeyAndVisible()
    }
}
