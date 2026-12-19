import UIKit

// MARK: - Adaptive color factory
//
// The factory mirrors slide 10 of the Light/Dark lecture:
// a dynamic UIColor resolves the light or dark color from the current trait
// collection. Every app color below is declared through this single entry point.

extension UIColor {
    static func createColor(lightMode: UIColor, darkMode: UIColor) -> UIColor {
        guard #available(iOS 13.0, *) else {
            return lightMode
        }
        return UIColor { traitCollection in
            return traitCollection.userInterfaceStyle == .light ? lightMode : darkMode
        }
    }

    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - App semantic color palette

enum AppTheme {

    /// Semantic palette inspired by Semantic UI's meaning-based colors and
    /// adapted for readable contrast on iOS in both appearances.
    enum Color {

        // MARK: Backgrounds and surfaces

        /// Main screen background (pale cool gray in light, near-black blue-gray in dark).
        static let background = UIColor.createColor(
            lightMode: UIColor(hex: 0xF1F4F8),
            darkMode: UIColor(hex: 0x0E131A)
        )

        /// Grouped table and secondary screen background.
        static let groupedBackground = UIColor.createColor(
            lightMode: UIColor(hex: 0xE8EDF3),
            darkMode: UIColor(hex: 0x0A0F15)
        )

        /// Primary card, cell and header surface.
        static let surface = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0x19212C)
        )

        /// Raised/elevated surface for fields and focused controls.
        static let elevatedSurface = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0x222C39)
        )

        /// Quiet neutral fill for inactive controls and placeholders.
        static let mutedSurface = UIColor.createColor(
            lightMode: UIColor(hex: 0xE7ECF2),
            darkMode: UIColor(hex: 0x2A3543)
        )

        /// Text/input field fill.
        static let fieldBackground = UIColor.createColor(
            lightMode: UIColor(hex: 0xF8FAFC),
            darkMode: UIColor(hex: 0x121922)
        )

        /// Backdrop behind photo content.
        static let imageBackdrop = UIColor.createColor(
            lightMode: UIColor(hex: 0xE9EEF4),
            darkMode: UIColor(hex: 0x05080C)
        )

        /// Modal dimming for the fullscreen avatar viewer.
        static let overlay = UIColor.createColor(
            lightMode: UIColor(white: 0.0, alpha: 0.62),
            darkMode: UIColor(white: 0.0, alpha: 0.78)
        )

        /// Soft shadow for lifted action controls.
        static let shadow = UIColor.createColor(
            lightMode: UIColor(white: 0.0, alpha: 0.24),
            darkMode: UIColor(white: 0.0, alpha: 0.65)
        )

        // MARK: Text and icons

        static let textPrimary = UIColor.createColor(
            lightMode: UIColor(hex: 0x1B2430),
            darkMode: UIColor(hex: 0xF2F5F9)
        )

        static let textSecondary = UIColor.createColor(
            lightMode: UIColor(hex: 0x5B6779),
            darkMode: UIColor(hex: 0xA9B4C3)
        )

        static let textTertiary = UIColor.createColor(
            lightMode: UIColor(hex: 0x98A2B3),
            darkMode: UIColor(hex: 0x808C9C)
        )

        static let placeholder = UIColor.createColor(
            lightMode: UIColor(hex: 0x748093),
            darkMode: UIColor(hex: 0x7F8B9C)
        )

        /// Text/icons placed on a saturated colored button.
        static let buttonTitle = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0xFFFFFF)
        )

        /// Text/icons placed over photos, video backdrops or dimmed overlays.
        static let textOnMedia = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0xFFFFFF)
        )

        // MARK: Borders and separators

        static let separator = UIColor.createColor(
            lightMode: UIColor(hex: 0xDCE3EB),
            darkMode: UIColor(hex: 0x2C3746)
        )

        static let border = UIColor.createColor(
            lightMode: UIColor(hex: 0xCBD4E0),
            darkMode: UIColor(hex: 0x3A4758)
        )

        static let avatarBorder = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0x4B5B70)
        )

        // MARK: Semantic UI inspired meaning colors

        static let primary = UIColor.createColor(
            lightMode: UIColor(hex: 0x2185D0),
            darkMode: UIColor(hex: 0x6CB6FF)
        )

        static let primaryPressed = UIColor.createColor(
            lightMode: UIColor(hex: 0x1A6DAE),
            darkMode: UIColor(hex: 0x4E9DEB)
        )

        /// Saturated blue used as a filled action background (white label in both themes).
        static let primaryButton = UIColor.createColor(
            lightMode: UIColor(hex: 0x1B6FBD),
            darkMode: UIColor(hex: 0x2769B3)
        )

        static let secondaryButton = UIColor.createColor(
            lightMode: UIColor(hex: 0xE5EDF6),
            darkMode: UIColor(hex: 0x273341)
        )

        static let secondaryButtonTitle = UIColor.createColor(
            lightMode: UIColor(hex: 0x1B64AA),
            darkMode: UIColor(hex: 0x8CC4FF)
        )

        static let positive = UIColor.createColor(
            lightMode: UIColor(hex: 0x157A37),
            darkMode: UIColor(hex: 0x54D77A)
        )

        static let positiveButton = UIColor.createColor(
            lightMode: UIColor(hex: 0x1E8548),
            darkMode: UIColor(hex: 0x1F7E4D)
        )

        static let warning = UIColor.createColor(
            lightMode: UIColor(hex: 0xC96A06),
            darkMode: UIColor(hex: 0xFFB454)
        )

        static let warningButton = UIColor.createColor(
            lightMode: UIColor(hex: 0xB65A00),
            darkMode: UIColor(hex: 0xA65316)
        )

        static let negative = UIColor.createColor(
            lightMode: UIColor(hex: 0xC62828),
            darkMode: UIColor(hex: 0xFF7070)
        )

        static let negativeButton = UIColor.createColor(
            lightMode: UIColor(hex: 0xC42F2F),
            darkMode: UIColor(hex: 0xB53434)
        )

        static let info = UIColor.createColor(
            lightMode: UIColor(hex: 0x168A9E),
            darkMode: UIColor(hex: 0x4DD4E8)
        )

        static let accent = UIColor.createColor(
            lightMode: UIColor(hex: 0x5D4FD1),
            darkMode: UIColor(hex: 0xB6A8FF)
        )

        static let accentButton = UIColor.createColor(
            lightMode: UIColor(hex: 0x5A4BC2),
            darkMode: UIColor(hex: 0x5547B8)
        )

        static let neutralButton = UIColor.createColor(
            lightMode: UIColor(hex: 0x5F6B7B),
            darkMode: UIColor(hex: 0x465366)
        )

        // MARK: Bars

        static let barBackground = UIColor.createColor(
            lightMode: UIColor(hex: 0xFFFFFF),
            darkMode: UIColor(hex: 0x111820)
        )

        static let barSeparator = UIColor.createColor(
            lightMode: UIColor(hex: 0xDCE3EB),
            darkMode: UIColor(hex: 0x283240)
        )
    }
}
