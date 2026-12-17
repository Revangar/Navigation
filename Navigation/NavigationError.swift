import Foundation

enum NavigationError: Error, LocalizedError {
    case emptyLogin
    case emptyPassword
    case authenticationUnavailable
    case invalidCredentials
    case userNotFound(login: String)
    case invalidPostIndex(Int)

    var errorDescription: String? {
        switch self {
        case .emptyLogin:
            return L10n.tr("auth.enter_email")
        case .emptyPassword:
            return L10n.tr("auth.enter_password_error")
        case .authenticationUnavailable:
            return L10n.tr("auth.unavailable")
        case .invalidCredentials:
            return L10n.tr("auth.invalid_credentials")
        case .userNotFound(let login):
            return L10n.format("auth.user_not_found", login)
        case .invalidPostIndex:
            return L10n.tr("error.empty_post")
        }
    }
}
