import UIKit

final class RootTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        let cardsVC = CardsViewController()
        let settingsVC = SettingsViewController()

        viewControllers = [
            makeNav(root: cardsVC, title: "Cards", image: "creditcard"),
            makeNav(root: settingsVC, title: "Settings", image: "gearshape"),
        ]

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSelectTab(_:)),
            name: .airCardSelectTab,
            object: nil
        )
#if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-openSettings") {
            selectedIndex = 1
        }
#endif
    }

    private func makeNav(root: UIViewController, title: String, image: String) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.navigationBar.prefersLargeTitles = true
        let item = UITabBarItem(
            title: title,
            image: UIImage(systemName: image),
            selectedImage: UIImage(systemName: image)
        )
        nav.tabBarItem = item
        return nav
    }

    @objc private func handleSelectTab(_ notification: Notification) {
        if let index = notification.object as? Int, index >= 0, index < (viewControllers?.count ?? 0) {
            selectedIndex = index
        }
    }
}
