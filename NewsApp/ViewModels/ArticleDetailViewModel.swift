import Foundation
import SwiftUI

/// ViewModel governing the detail screen and Gmail-style swipe pager.
@MainActor
public final class ArticleDetailViewModel: ObservableObject {
    @Published public private(set) var articles: [Article]
    @Published public var selectedArticleId: Int
    @Published public private(set) var isLoadingDetail: Bool = false
    @Published public var errorMessage: String?

    private let networkService: NetworkServiceProtocol

    public init(
        initialArticle: Article,
        articleList: [Article],
        networkService: NetworkServiceProtocol = NetworkService()
    ) {
        self.selectedArticleId = initialArticle.id
        self.articles = articleList.isEmpty ? [initialArticle] : articleList
        self.networkService = networkService
    }

    /// The currently active article in the pager.
    public var currentArticle: Article? {
        articles.first(where: { $0.id == selectedArticleId })
    }

    /// The current index of the active article in the articles list.
    public var currentIndex: Int {
        articles.firstIndex(where: { $0.id == selectedArticleId }) ?? 0
    }

    /// Returns true if there is a next article available to swipe to.
    public var hasNext: Bool {
        currentIndex < articles.count - 1
    }

    /// Returns true if there is a previous article available to swipe to.
    public var hasPrevious: Bool {
        currentIndex > 0
    }

    /// Moves to the next article programmatically.
    public func selectNextArticle() {
        guard hasNext else { return }
        selectedArticleId = articles[currentIndex + 1].id
    }

    /// Moves to the previous article programmatically.
    public func selectPreviousArticle() {
        guard hasPrevious else { return }
        selectedArticleId = articles[currentIndex - 1].id
    }

    /// Refreshes the details of the active article from API.
    public func refreshCurrentArticle() async {
        isLoadingDetail = true
        errorMessage = nil

        do {
            let updated = try await networkService.fetchArticleDetail(id: selectedArticleId)
            if let idx = articles.firstIndex(where: { $0.id == selectedArticleId }) {
                articles[idx] = updated
            }
            isLoadingDetail = false
        } catch {
            isLoadingDetail = false
            self.errorMessage = error.localizedDescription
        }
    }
}
