import XCTest
@testable import Navigation

final class NetworkServiceTests: XCTestCase {

    private let url = URL(string: "https://example.com/data")!
    private var session: NetworkSessionStub!
    private var sut: NetworkService!

    override func setUp() {
        super.setUp()
        session = NetworkSessionStub()
        sut = NetworkService(session: session)
    }

    override func tearDown() {
        sut = nil
        session = nil
        super.tearDown()
    }

    func testRequest_whenStatusCodeIs2xx_returnsData() throws {
        let expectedData = Data("response body".utf8)
        session.data = expectedData
        session.response = makeResponse(statusCode: 200)

        let result = try XCTUnwrap(performRequest())

        XCTAssertEqual(try result.get(), expectedData)
        XCTAssertEqual(session.requestedURLs, [url])
    }

    func testRequest_whenStatusCodeIsNot2xx_returnsInvalidStatusCode() throws {
        session.data = Data()
        session.response = makeResponse(statusCode: 404)

        let result = try XCTUnwrap(performRequest())

        XCTAssertEqual(serviceError(from: result), .invalidStatusCode(404))
    }

    func testRequest_whenResponseIsNotHTTP_returnsInvalidResponse() throws {
        session.response = URLResponse(
            url: url,
            mimeType: nil,
            expectedContentLength: 0,
            textEncodingName: nil
        )

        let result = try XCTUnwrap(performRequest())

        XCTAssertEqual(serviceError(from: result), .invalidResponse)
    }

    func testRequest_whenDataIsNil_returnsEmptyData() throws {
        session.response = makeResponse(statusCode: 200)
        session.data = nil

        let result = try XCTUnwrap(performRequest())

        XCTAssertEqual(serviceError(from: result), .emptyData)
    }

    func testRequest_whenSessionFails_returnsUnderlyingError() throws {
        session.error = URLError(.notConnectedToInternet)

        let result = try XCTUnwrap(performRequest())

        guard case .failure(let error as URLError) = result else {
            XCTFail("Expected URLError")
            return
        }
        XCTAssertEqual(error.code, .notConnectedToInternet)
    }

    private func performRequest() -> Result<Data, Error>? {
        var receivedResult: Result<Data, Error>?
        sut.request(url: url) { receivedResult = $0 }
        return receivedResult
    }

    private func makeResponse(statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    private func serviceError(from result: Result<Data, Error>) -> NetworkServiceError? {
        guard case .failure(let error) = result else { return nil }
        return error as? NetworkServiceError
    }
}

private final class NetworkSessionStub: NetworkSessionProtocol {

    var data: Data?
    var response: URLResponse?
    var error: Error?

    private(set) var requestedURLs: [URL] = []

    func request(url: URL, completion: @escaping (Data?, URLResponse?, Error?) -> Void) {
        requestedURLs.append(url)
        completion(data, response, error)
    }
}
