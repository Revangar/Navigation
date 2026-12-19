import UIKit

/// A screen or view that owns non-automatic appearance values (for example
/// CALayer border/shadow CGColors) can refresh them through this protocol.
protocol Themeable: AnyObject {
    func applyTheme()
}

/// Central appearance configuration. Dynamic colors follow the system
/// Light/Dark appearance automatically; UIAppearance supplies the common
/// navigation/tab/table/control chrome while each screen owns its local styles.
final class ThemeManager {

    static let shared = ThemeManager()
    private init() {}

    func applyAppearance() {
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithOpaqueBackground()
        navigationAppearance.backgroundColor = AppTheme.Color.barBackground
        navigationAppearance.shadowColor = AppTheme.Color.barSeparator
        navigationAppearance.titleTextAttributes = [
            .foregroundColor: AppTheme.Color.textPrimary
        ]
        navigationAppearance.largeTitleTextAttributes = [
            .foregroundColor: AppTheme.Color.textPrimary
        ]

        let navigationBar = UINavigationBar.appearance()
        navigationBar.standardAppearance = navigationAppearance
        navigationBar.compactAppearance = navigationAppearance
        navigationBar.scrollEdgeAppearance = navigationAppearance
        navigationBar.compactScrollEdgeAppearance = navigationAppearance
        navigationBar.tintColor = AppTheme.Color.primary

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = AppTheme.Color.barBackground
        tabAppearance.shadowColor = AppTheme.Color.barSeparator

        let itemAppearance = tabAppearance.stackedLayoutAppearance
        itemAppearance.normal.iconColor = AppTheme.Color.textSecondary
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: AppTheme.Color.textSecondary
        ]
        itemAppearance.selected.iconColor = AppTheme.Color.primary
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: AppTheme.Color.primary
        ]

        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabAppearance
        tabBar.scrollEdgeAppearance = tabAppearance
        tabBar.tintColor = AppTheme.Color.primary
        tabBar.unselectedItemTintColor = AppTheme.Color.textSecondary

        UITableView.appearance().backgroundColor = AppTheme.Color.background
        UITableViewCell.appearance().backgroundColor = AppTheme.Color.surface

        UISwitch.appearance().onTintColor = AppTheme.Color.primary
        UIBarButtonItem.appearance().tintColor = AppTheme.Color.primary
        UITextField.appearance().tintColor = AppTheme.Color.primary
        UITextView.appearance().tintColor = AppTheme.Color.primary
    }

    func applyTheme(to window: UIWindow) {
        window.backgroundColor = AppTheme.Color.background
        window.tintColor = AppTheme.Color.primary
        applyAppearance()
    }

    /// Resolves a dynamic color for the supplied traits (used for CALayer
    /// properties, which do not participate in UIColor dynamic resolution).
    func cgColor(_ color: UIColor, for traitCollection: UITraitCollection) -> CGColor {
        color.resolvedColor(with: traitCollection).cgColor
    }

    /// Recursively lets Themeable views refresh layer-owned colors after a
    /// Light/Dark appearance change.
    func refreshTheme(in root: UIView?) {
        guard let root else { return }
        if let themeable = root as? Themeable {
            themeable.applyTheme()
        }
        for subview in root.subviews {
            refreshTheme(in: subview)
        }
    }
}
