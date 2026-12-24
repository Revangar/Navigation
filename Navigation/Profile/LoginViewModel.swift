import Foundation

final class LoginViewModel {

    enum State: Equatable {
        case idle
        case loading
        case success(email: String)
        case failure(message: String)
    }

    private let service: LoginServiceProtocol

    private(set) var state: State = .idle {
        didSet {
            onStateChanged?(state)
        }
    }

    var onStateChanged: ((State) -> Void)?

    init(service: LoginServiceProtocol) {
        self.service = service
    }

    func logIn(email: String?, password: String?) {
        guard let credentials = validatedCredentials(email: email, password: password) else {
            return
        }

        state = .loading
        service.checkCredentials(
            email: credentials.email,
            password: credentials.password
        ) { [weak self] result in
            self?.handle(result: result, email: credentials.email)
        }
    }

    func signUp(email: String?, password: String?) {
        guard let credentials = validatedCredentials(email: email, password: password) else {
            return
        }

        state = .loading
        service.signUp(
            email: credentials.email,
            password: credentials.password
        ) { [weak self] result in
            self?.handle(result: result, email: credentials.email)
        }
    }

    private func validatedCredentials(
        email: String?,
        password: String?
    ) -> (email: String, password: String)? {
        let email = email?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = password?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !email.isEmpty else {
            state = .failure(message: NavigationError.emptyLogin.localizedDescription)
            return nil
        }

        guard !password.isEmpty else {
            state = .failure(message: NavigationError.emptyPassword.localizedDescription)
            return nil
        }

        return (email, password)
    }

    private func handle(result: Result<Void, Error>, email: String) {
        switch result {
        case .success:
            state = .success(email: email)
        case .failure(let error):
            state = .failure(message: error.localizedDescription)
        }
    }
}
