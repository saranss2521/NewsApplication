import XCTest
@testable import NewsApp

@MainActor
final class BookmarkManagerTests: XCTestCase {
    private var bookmarkManager: BookmarkManager!

    override func setUp() {
        super.setUp()
        bookmarkManager = BookmarkManager.shared
    }

    func testToggleBookmark() {
        let testArticle = Article(
            id: 99999,
            title: "Test Bookmark Article",
            url: "https://example.com/test",
            imageUrl: nil,
            newsSite: "Test Site",
            summary: "Summary for bookmark test",
            publishedAt: Date()
        )

        // Ensure clean state for this ID
        bookmarkManager.removeBookmark(articleId: testArticle.id)
        XCTAssertFalse(bookmarkManager.isBookmarked(articleId: testArticle.id))

        // Toggle on
        bookmarkManager.toggleBookmark(article: testArticle)
        XCTAssertTrue(bookmarkManager.isBookmarked(articleId: testArticle.id))

        // Toggle off
        bookmarkManager.toggleBookmark(article: testArticle)
        XCTAssertFalse(bookmarkManager.isBookmarked(articleId: testArticle.id))
    }

    func testThemeManagerToggle() {
        let themeManager = ThemeManager.shared
        let initial = themeManager.isDarkMode

        themeManager.toggleTheme()
        XCTAssertEqual(themeManager.isDarkMode, !initial)

        themeManager.toggleTheme()
        XCTAssertEqual(themeManager.isDarkMode, initial)
    }
}
