import Foundation
import StorageService

protocol FeedModelProtocol {
    func check(word: String) -> Bool
    func post(at index: Int) -> Result<Post, NavigationError>
}

final class FeedModel: FeedModelProtocol {

    private let secretWord: String
    private let posts: [Post]

    init(secretWord: String = "swift") {
        let normalizedSecretWord = secretWord.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalizedSecretWord.isEmpty else {
            preconditionFailure("FeedModel requires a non-empty secretWord")
        }

        self.secretWord = normalizedSecretWord
        self.posts = [
            Post(
                author: L10n.tr("feed.first_author"),
                description: L10n.tr("feed.first_description"),
                image: "post1",
                likes: 100,
                views: 150
            ),
            Post(
                author: L10n.tr("feed.second_author"),
                description: L10n.tr("feed.second_description"),
                image: "post2",
                likes: 200,
                views: 250
            )
        ]
    }

    func check(word: String) -> Bool {
        word.caseInsensitiveCompare(secretWord) == .orderedSame
    }

    func post(at index: Int) -> Result<Post, NavigationError> {
        guard posts.indices.contains(index) else {
            return .failure(.invalidPostIndex(index))
        }

        return .success(posts[index])
    }
}
