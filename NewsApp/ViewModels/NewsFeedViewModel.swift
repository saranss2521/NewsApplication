import Foundation
import Combine
import SwiftUI

// MARK: - Feed View State

/// Represents the loading state of the news feed.
public enum FeedViewState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

// MARK: - News Feed View Model

/// ViewModel governing the Discover/News Feed screen following MVVM.
@MainActor
public final class NewsFeedViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published public private(set) var articles: [Article] = []

    @Published public private(set) var state: FeedViewState = .idle

    @Published public var searchText: String = ""

    @Published public private(set) var selectedCategory: NewsCategory = .all

    @Published public private(set) var isLoadingMore: Bool = false

    @Published public private(set) var isRefreshing: Bool = false

    @Published public private(set) var hasMorePages: Bool = true

    // MARK: - Private Properties

    private let networkService: NetworkServiceProtocol

    private var currentOffset: Int = 0

    private let pageSize: Int = 20

    private var totalCount: Int = 0

    private var cancellables = Set<AnyCancellable>()

    private var currentFetchTask: Task<Void, Never>?

    // MARK: - Initialization

    public init(
        networkService: NetworkServiceProtocol = NetworkService()
    ) {
        self.networkService = networkService
        setupSearchDebounce()
    }

    // MARK: - Public Actions

    /// Loads initial batch of articles.
    public func loadInitialArticles() async {

        guard state != .loading else {
            return
        }

        currentFetchTask?.cancel()

        currentFetchTask = Task { [weak self] in

            guard let self else {
                return
            }

            state = .loading
            currentOffset = 0
            hasMorePages = true

            await fetchArticles(
                offset: 0,
                isInitial: true
            )
        }

        await currentFetchTask?.value
    }

    /// Pull to refresh action.
    public func refresh() async {

        isRefreshing = true

        currentOffset = 0
        hasMorePages = true

        await fetchArticles(
            offset: 0,
            isInitial: false
        )

        isRefreshing = false
    }

    /// Immediate search submit.
    public func submitSearch() {

        currentFetchTask?.cancel()

        currentFetchTask = Task { [weak self] in

            guard let self else {
                return
            }

            await performSearch(
                query: searchText
            )
        }
    }

    /// Clears search and resets feed.
    public func clearSearch() {

        searchText = ""

        currentFetchTask?.cancel()

        currentFetchTask = Task { [weak self] in

            guard let self else {
                return
            }

            state = .loading
            articles = []
            currentOffset = 0
            hasMorePages = true

            await fetchArticles(
                offset: 0,
                isInitial: true
            )
        }
    }

    /// Triggered when user scrolls near the end of the list.
    public func loadMoreIfNeeded(
        currentItem: Article
    ) async {

        guard hasMorePages else {
            return
        }

        guard !isLoadingMore else {
            return
        }

        guard state == .loaded else {
            return
        }

        // Trigger pagination when within 4 items from the end.
        guard let currentIndex = articles.firstIndex(
            where: { $0.id == currentItem.id }
        ) else {
            return
        }

        guard currentIndex >= articles.count - 4 else {
            return
        }

        isLoadingMore = true

        let nextOffset = currentOffset + pageSize

        let activeSearch = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        do {

            let response = try await networkService.fetchArticles(
                limit: pageSize,
                offset: nextOffset,
                search: activeSearch.isEmpty
                    ? nil
                    : activeSearch,
                categoryKeyword: selectedCategory.searchKeyword
            )

            guard !Task.isCancelled else {
                isLoadingMore = false
                return
            }

            // Append unique articles only.
            let newArticles = response.results.filter { newArticle in
                !articles.contains {
                    $0.id == newArticle.id
                }
            }

            articles.append(contentsOf: newArticles)

            currentOffset = nextOffset

            totalCount = response.count

            hasMorePages =
                response.next != nil &&
                articles.count < response.count

            isLoadingMore = false

        } catch is CancellationError {

            isLoadingMore = false

        } catch {

            isLoadingMore = false
        }
    }

    /// Selects a category pill and reloads the feed.
    public func selectCategory(
        _ category: NewsCategory
    ) {

        guard selectedCategory != category else {
            return
        }

        selectedCategory = category

        // Clear search when switching category.
        searchText = ""

        currentFetchTask?.cancel()

        currentFetchTask = Task { [weak self] in

            guard let self else {
                return
            }

            state = .loading
            articles = []
            currentOffset = 0
            hasMorePages = true

            await fetchArticles(
                offset: 0,
                isInitial: true
            )
        }
    }

    // MARK: - Search Debounce

    private func setupSearchDebounce() {

        $searchText
            .dropFirst()
            .debounce(
                for: .milliseconds(350),
                scheduler: RunLoop.main
            )
            .removeDuplicates()
            .sink { [weak self] query in

                guard let self else {
                    return
                }

                self.currentFetchTask?.cancel()

                self.currentFetchTask = Task { [weak self] in

                    guard let self else {
                        return
                    }

                    await self.performSearch(
                        query: query
                    )
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Search

    private func performSearch(
        query: String
    ) async {

        state = .loading

        articles = []

        currentOffset = 0

        hasMorePages = true

        await fetchArticles(
            offset: 0,
            isInitial: true
        )
    }

    // MARK: - Fetch Articles

    private func fetchArticles(
        offset: Int,
        isInitial: Bool
    ) async {

        let activeSearch = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        do {

            let response = try await networkService.fetchArticles(
                limit: pageSize,
                offset: offset,
                search: activeSearch.isEmpty
                    ? nil
                    : activeSearch,
                categoryKeyword: activeSearch.isEmpty
                    ? selectedCategory.searchKeyword
                    : nil
            )

            guard !Task.isCancelled else {
                return
            }

            totalCount = response.count

            currentOffset = offset

            hasMorePages =
                response.next != nil &&
                response.results.count >= pageSize

            if response.results.isEmpty {

                articles = []

                state = .empty

            } else {

                articles = response.results

                state = .loaded
            }

        } catch is CancellationError {

            // Task was cancelled by a new search query.
            return

        } catch let error as NetworkError {

            guard !Task.isCancelled else {
                return
            }

            state = .error(
                error.localizedDescription
            )

        } catch {

            guard !Task.isCancelled else {
                return
            }

            state = .error(
                error.localizedDescription
            )
        }
    }
}
