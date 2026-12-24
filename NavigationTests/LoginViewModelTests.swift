import XCTest
@testable import Navigation

final class LoginViewModelTests: XCTestCase {

    private var service: LoginServiceStub!
    private var sut: LoginViewModel!

    override func setUp() {
        super.setUp()
        service = LoginServiceStub()
        sut = LoginViewModel(service: service)
    }

    override func tearDown() {
        sut = nil
        service = nil
        super.tearDown()
    }

    func testLogIn_whenCredentialsAreValid_callsServiceAndSetsSuccess() {
        sut.logIn(email: "user@example.com", password: "password")

        XCTAssertEqual(service.checkCredentialsCallCount, 1)
        XCTAssertEqual(service.signUpCallCount, 0)
        XCTAssertEqual(service.lastEmail, "user@example.com")
        XCTAssertEqual(service.lastPassword, "password")
        XCTAssertEqual(sut.state, .success(email: "user@example.com"))
    }

    func testLogIn_whenEmailIsEmpty_setsFailureAndDoesNotCallService() {
        sut.logIn(email: "   ", password: "password")

        XCTAssertEqual(sut.state, .failure(message: NavigationError.emptyLogin.localizedDescription))
        XCTAssertEqual(service.checkCredentialsCallCount, 0)
    }

    func testLogIn_whenPasswordIsEmpty_setsFailureAndDoesNotCallService() {
        sut.logIn(email: "user@example.com", password: "\n")

        XCTAssertEqual(sut.state, .failure(message: NavigationError.emptyPassword.localizedDescription))
        XCTAssertEqual(service.checkCredentialsCallCount, 0)
    }

    func testLogIn_trimsCredentialsBeforeCallingService() {
        sut.logIn(email: "  user@example.com\n", password: "  password  ")

        XCTAssertEqual(service.lastEmail, "user@example.com")
        XCTAssertEqual(service.lastPassword, "password")
        XCTAssertEqual(sut.state, .success(email: "user@example.com"))
    }

    func testLogIn_whenServiceFails_setsFailureMessage() {
        service.checkCredentialsResult = .failure(LoginServiceStubError.invalidCredentials)

        sut.logIn(email: "user@example.com", password: "password")

        XCTAssertEqual(
            sut.state,
            .failure(message: LoginServiceStubError.invalidCredentials.localizedDescription)
        )
    }

    func testLogIn_notifiesAboutLoadingAndSuccess() {
        service.completesImmediately = false
        var states: [LoginViewModel.State] = []
        sut.onStateChanged = { states.append($0) }

        sut.logIn(email: "user@example.com", password: "password")

        XCTAssertEqual(states, [.loading])
        XCTAssertEqual(sut.state, .loading)

        service.checkCredentialsCompletion?(.success(()))

        XCTAssertEqual(states, [.loading, .success(email: "user@example.com")])
    }

    func testSignUp_whenCredentialsAreValid_callsServiceAndSetsSuccess() {
        sut.signUp(email: "user@example.com", password: "password")

        XCTAssertEqual(service.signUpCallCount, 1)
        XCTAssertEqual(service.checkCredentialsCallCount, 0)
        XCTAssertEqual(service.lastEmail, "user@example.com")
        XCTAssertEqual(service.lastPassword, "password")
        XCTAssertEqual(sut.state, .success(email: "user@example.com"))
    }

    func testSignUp_whenEmailIsEmpty_setsFailureAndDoesNotCallService() {
        sut.signUp(email: nil, password: "password")

        XCTAssertEqual(sut.state, .failure(message: NavigationError.emptyLogin.localizedDescription))
        XCTAssertEqual(service.signUpCallCount, 0)
    }

    func testSignUp_whenServiceFails_setsFailureMessage() {
        service.signUpResult = .failure(LoginServiceStubError.invalidCredentials)

        sut.signUp(email: "user@example.com", password: "password")

        XCTAssertEqual(
            sut.state,
            .failure(message: LoginServiceStubError.invalidCredentials.localizedDescription)
        )
    }

    func testSignUp_notifiesAboutLoadingAndSuccess() {
        service.completesImmediately = false
        var states: [LoginViewModel.State] = []
        sut.onStateChanged = { states.append($0) }

        sut.signUp(email: "user@example.com", password: "password")

        XCTAssertEqual(states, [.loading])

        service.signUpCompletion?(.success(()))

        XCTAssertEqual(states, [.loading, .success(email: "user@example.com")])
    }
}

private enum LoginServiceStubError: LocalizedError {
    case invalidCredentials

    var errorDescription: String? {
        "Invalid email or password"
    }
}

private final class LoginServiceStub: LoginServiceProtocol {

    var checkCredentialsResult: Result<Void, Error> = .success(())
    var signUpResult: Result<Void, Error> = .success(())
    var completesImmediately = true

    private(set) var checkCredentialsCallCount = 0
    private(set) var signUpCallCount = 0
    private(set) var lastEmail: String?
    private(set) var lastPassword: String?
    private(set) var checkCredentialsCompletion: ((Result<Void, Error>) -> Void)?
    private(set) var signUpCompletion: ((Result<Void, Error>) -> Void)?

    func checkCredentials(
        email: String,
        password: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        checkCredentialsCallCount += 1
        lastEmail = email
        lastPassword = password
        checkCredentialsCompletion = completion

        guard completesImmediately else { return }
        completion(checkCredentialsResult)
    }

    func signUp(
        email: String,
        password: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        signUpCallCount += 1
        lastEmail = email
        lastPassword = password
        signUpCompletion = completion

        guard completesImmediately else { return }
        completion(signUpResult)
    }
}
