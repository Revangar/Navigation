import Foundation

protocol NetworkSessionProtocol {
    func request(
        url: URL,
        completion: @escaping (Data?, URLResponse?, Error?) -> Void
    )
}

final class URLSessionNetworkSession: NetworkSessionProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request(
        url: URL,
        completion: @escaping (Data?, URLResponse?, Error?) -> Void
    ) {
        session.dataTask(with: url, completionHandler: completion).resume()
    }
}
