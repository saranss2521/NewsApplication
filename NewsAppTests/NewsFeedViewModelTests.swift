import XCTest
@testable import NewsApp

@MainActor
final class NewsFeedViewModelTests: XCTestCase {
    private var mockNetworkService: MockNetworkService!
    private var viewModel: NewsFeedViewModel!

    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        viewModel = NewsFeedViewModel(networkService: mockNetworkService)
    }

    override func tearDown() {
        viewModel = nil
        mockNetworkService = nil
        super.tearDown()
    }

    func testInitialLoadSuccess() async {
        let sampleArticle = Article(
            id: 1,
            title: "Test Title",
            url: "https://example.com",
            imageUrl: nil,
            newsSite: "NASA",
            summary: "Test Summary",
            publishedAt: Date()
        )

        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 1,
            next: nil,
            previous: nil,
            results: [sampleArticle]
        )

        await viewModel.loadInitialArticles()

        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertEqual(viewModel.articles.count, 1)
        XCTAssertEqual(viewModel.articles.first?.id, 1)
    }

    func testInitialLoadEmpty() async {
        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 0,
            next: nil,
            previous: nil,
            results: []
        )

        await viewModel.loadInitialArticles()

        XCTAssertEqual(viewModel.state, .empty)
        XCTAssertTrue(viewModel.articles.isEmpty)
    }

    func testInitialLoadError() async {
        mockNetworkService.shouldThrowError = true
        mockNetworkService.errorToThrow = .networkFailure("No internet")

        await viewModel.loadInitialArticles()

        if case .error(let msg) = viewModel.state {
            XCTAssertTrue(msg.contains("No internet"))
        } else {
            XCTFail("Expected error state, got \(viewModel.state)")
        }
    }

    func testSearchSubmitsAndFiltersArticles() async {
        let searchedArticle = Article(
            id: 55,
            title: "Artemis Moon Mission",
            url: "https://example.com/artemis",
            imageUrl: nil,
            newsSite: "NASA",
            summary: "NASA plans moon landing",
            publishedAt: Date()
        )

        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 1,
            next: nil,
            previous: nil,
            results: [searchedArticle]
        )

        viewModel.searchText = "Artemis"
        viewModel.submitSearch()

        try? await Task.sleep(nanoseconds: 100_000_000)

        XCTAssertEqual(mockNetworkService.lastSearchQuery, "Artemis")
        XCTAssertEqual(viewModel.articles.count, 1)
        XCTAssertEqual(viewModel.articles.first?.title, "Artemis Moon Mission")
    }

    func testCategorySelectionTriggersReload() async {
        let sample = Article(
            id: 10,
            title: "SpaceX Rocket",
            url: "https://example.com",
            imageUrl: nil,
            newsSite: "SpaceX",
            summary: "Falcon 9",
            publishedAt: Date()
        )
        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 1,
            next: nil,
            previous: nil,
            results: [sample]
        )

        viewModel.selectCategory(.spacex)

        // Wait brief moment for async task
        try? await Task.sleep(nanoseconds: 100_000_000)

        XCTAssertEqual(viewModel.selectedCategory, .spacex)
        XCTAssertEqual(mockNetworkService.lastCategoryKeyword, "SpaceX")
    }

    func testPaginationLoadsMoreArticles() async {
        let initialArticles = (1...20).map { id in
            Article(
                id: id,
                title: "Article \(id)",
                url: "https://example.com/\(id)",
                imageUrl: nil,
                newsSite: "SpaceNews",
                summary: "Summary \(id)",
                publishedAt: Date()
            )
        }

        let page2Articles = (21...40).map { id in
            Article(
                id: id,
                title: "Article \(id)",
                url: "https://example.com/\(id)",
                imageUrl: nil,
                newsSite: "SpaceNews",
                summary: "Summary \(id)",
                publishedAt: Date()
            )
        }

        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 40,
            next: "https://api.spaceflightnewsapi.net/v4/articles/?limit=20&offset=20",
            previous: nil,
            results: initialArticles
        )

        await viewModel.loadInitialArticles()
        XCTAssertEqual(viewModel.articles.count, 20)

        mockNetworkService.mockArticlesResponse = APIResponse(
            count: 40,
            next: nil,
            previous: "https://api.spaceflightnewsapi.net/v4/articles/?limit=20&offset=0",
            results: page2Articles
        )

        // Trigger pagination on 19th item
        await viewModel.loadMoreIfNeeded(currentItem: initialArticles[18])

        XCTAssertEqual(viewModel.articles.count, 40)
        XCTAssertEqual(mockNetworkService.lastOffset, 20)
    }
}
