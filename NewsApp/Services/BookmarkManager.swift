import Foundation
import Combine

/// Manages bookmarked/favorite articles with persistence in UserDefaults.
@MainActor
public final class BookmarkManager: ObservableObject {
    public static let shared = BookmarkManager()

    private let userDefaultsKey = "Saved_News_Articles_Key"

    @Published public private(set) var bookmarkedArticles: [Article] = []

    public init() {
        loadBookmarks()
    }

    public func isBookmarked(articleId: Int) -> Bool {
        bookmarkedArticles.contains(where: { $0.id == articleId })
    }

    public func toggleBookmark(article: Article) {
        if let index = bookmarkedArticles.firstIndex(where: { $0.id == article.id }) {
            bookmarkedArticles.remove(at: index)
        } else {
            bookmarkedArticles.insert(article, at: 0)
        }
        saveBookmarks()
    }

    public func removeBookmark(articleId: Int) {
        bookmarkedArticles.removeAll(where: { $0.id == articleId })
        saveBookmarks()
    }

    private func saveBookmarks() {
        do {
            let data = try JSONEncoder().encode(bookmarkedArticles)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Failed to encode bookmarks: \(error)")
        }
    }

    private func loadBookmarks() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else { return }
        do {
            let articles = try JSONDecoder().decode([Article].self, from: data)
            self.bookmarkedArticles = articles
        } catch {
            print("Failed to decode bookmarks: \(error)")
        }
    }
}
