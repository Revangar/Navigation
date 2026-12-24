import XCTest
@testable import Navigation
import StorageService

final class FeedViewModelTests: XCTestCase {

    private var model: FeedModelStub!
    private var sut: FeedViewModel!

    override func setUp() {
        super.setUp()
        model = FeedModelStub()
        sut = FeedViewModel(model: model)
    }

    override func tearDown() {
        sut = nil
        model = nil
        super.tearDown()
    }

    func testCheckGuess_whenWordMatches_setsCorrectState() {
        model.checkResult = true

        sut.checkGuess("swift")

        XCTAssertEqual(sut.state, .correct)
        XCTAssertEqual(model.checkedWords, ["swift"])
    }

    func testCheckGuess_whenWordDoesNotMatch_setsIncorrectState() {
        model.checkResult = false

        sut.checkGuess("kotlin")

        XCTAssertEqual(sut.state, .incorrect)
        XCTAssertEqual(model.checkedWords, ["kotlin"])
    }

    func testCheckGuess_whenWordIsEmpty_setsEmptyStateWithoutCallingModel() {
        sut.checkGuess("   ")

        XCTAssertEqual(sut.state, .empty)
        XCTAssertTrue(model.checkedWords.isEmpty)
    }

    func testCheckGuess_whenWordIsNil_setsEmptyState() {
        sut.checkGuess(nil)

        XCTAssertEqual(sut.state, .empty)
        XCTAssertTrue(model.checkedWords.isEmpty)
    }

    func testCheckGuess_trimsWhitespaceAndNewlinesBeforeChecking() {
        model.checkResult = true

        sut.checkGuess("  swift\n")

        XCTAssertEqual(model.checkedWords, ["swift"])
        XCTAssertEqual(sut.state, .correct)
    }

    func testCheckGuess_notifiesAboutStateChange() {
        var states: [FeedViewModel.GuessState] = []
        sut.onStateChanged = { states.append($0) }
        model.checkResult = true

        sut.checkGuess("swift")

        XCTAssertEqual(states, [.correct])
    }

    func testCheckGuess_withRealModel_isCaseInsensitive() {
        let sut = FeedViewModel(model: FeedModel(secretWord: "swift"))

        sut.checkGuess("SWIFT")

        XCTAssertEqual(sut.state, .correct)
    }

    func testPost_whenIndexIsValid_returnsPostFromModel() {
        let post = Post(
            author: "author",
            description: "description",
            image: "post1",
            likes: 1,
            views: 2
        )
        model.postResult = .success(post)

        let result = sut.post(at: 1)

        XCTAssertEqual(result?.author, post.author)
        XCTAssertEqual(result?.description, post.description)
        XCTAssertEqual(result?.image, post.image)
        XCTAssertEqual(result?.likes, post.likes)
        XCTAssertEqual(result?.views, post.views)
        XCTAssertEqual(model.requestedIndexes, [1])
    }

    func testPost_whenIndexIsInvalid_returnsNil() {
        model.postResult = .failure(.invalidPostIndex(5))

        XCTAssertNil(sut.post(at: 5))
        XCTAssertEqual(model.requestedIndexes, [5])
        XCTAssertEqual(sut.state, .idle)
    }
}

private final class FeedModelStub: FeedModelProtocol {

    var checkResult = false
    var postResult: Result<Post, NavigationError> = .failure(.invalidPostIndex(0))

    private(set) var checkedWords: [String] = []
    private(set) var requestedIndexes: [Int] = []

    func check(word: String) -> Bool {
        checkedWords.append(word)
        return checkResult
    }

    func post(at index: Int) -> Result<Post, NavigationError> {
        requestedIndexes.append(index)
        return postResult
    }
}
