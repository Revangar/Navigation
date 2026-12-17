import Foundation

/// iOS selects localization resources based on the preferred app language.
/// Keep user-facing text in Localizable.strings, not in Swift UI definitions.
enum L10n {
    static func tr(_ key: String) -> String {
        NSLocalizedString(key, tableName: "Localizable", bundle: .main,
                          value: key, comment: "User-visible app string")
    }

    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: tr(key), locale: Locale.current, arguments: arguments)
    }

    static func likes(_ count: Int) -> String {
        String.localizedStringWithFormat(
            NSLocalizedString("post.likes.count", comment: "Plural likes count"),
            count
        )
    }

    static func views(_ count: Int) -> String {
        String.localizedStringWithFormat(
            NSLocalizedString("post.views.count", comment: "Plural view count"),
            count
        )
    }
}
