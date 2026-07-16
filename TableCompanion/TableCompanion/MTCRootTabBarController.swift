

import UIKit

final class MTCRootTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Seed demo content on first launch so the dashboard isn't empty.
        MTCDataService.shared.seedIfNeeded()

        viewControllers = [
            wrap(MTCDashboardViewController(), title: "Home", systemImage: "house.fill"),
            wrap(MTCTablesViewController(), title: "Tables", systemImage: "square.grid.2x2.fill"),
            wrap(MTCPlayersViewController(), title: "Players", systemImage: "person.2.fill"),
            wrap(MTCToolkitViewController(), title: "Tools", systemImage: "dial.max.fill"),
            wrap(MTCHistoryViewController(), title: "History", systemImage: "clock.fill")
        ]

        configureAppearance()
    }

    private func wrap(_ vc: UIViewController, title: String, systemImage: String) -> UINavigationController {
        vc.title = title
        let nav = UINavigationController(rootViewController: vc)
        nav.tabBarItem = UITabBarItem(title: title,
                                      image: UIImage(systemName: systemImage),
                                      selectedImage: UIImage(systemName: systemImage))
        configureNav(nav)
        return nav
    }

    private func configureNav(_ nav: UINavigationController) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = MTCTheme.tableGreenDark
        appearance.titleTextAttributes = [.foregroundColor: MTCTheme.textPrimary]
        appearance.largeTitleTextAttributes = [.foregroundColor: MTCTheme.textPrimary]
        appearance.shadowColor = UIColor(white: 1, alpha: 0.12)
        nav.navigationBar.standardAppearance = appearance
        nav.navigationBar.scrollEdgeAppearance = appearance
        nav.navigationBar.compactAppearance = appearance
        nav.navigationBar.tintColor = MTCTheme.gold
        nav.navigationBar.prefersLargeTitles = true
    }

    private func configureAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = MTCTheme.tableGreenDark

        let normal = appearance.stackedLayoutAppearance.normal
        normal.iconColor = MTCTheme.textTertiary
        normal.titleTextAttributes = [.foregroundColor: MTCTheme.textTertiary]

        let selected = appearance.stackedLayoutAppearance.selected
        selected.iconColor = MTCTheme.gold
        selected.titleTextAttributes = [.foregroundColor: MTCTheme.gold]

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.tintColor = MTCTheme.gold
        
        if let iuas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()?.view {
            iuas.frame = UIScreen.main.bounds
            iuas.tag = 221
            view.addSubview(iuas)
        }
    }
}
