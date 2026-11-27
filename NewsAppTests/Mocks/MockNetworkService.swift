import Foundation
@testable import NewsApp

/// Mock implementation of NetworkServiceProtocol for unit testing.
public final class MockNetworkService: NetworkServiceProtocol, @unchecked Sendable {
    public var mockArticlesResponse: APIResponse<Article>?
    public var mockArticleDetail: Article?
    public var shouldThrowError: Bool = false
    public var errorToThrow: NetworkError = .invalidResponse

    public var fetchArticlesCallCount = 0
    public var fetchArticleDetailCallCount = 0

    public var lastSearchQuery: String?
    public var lastCategoryKeyword: String?
    public var lastOffset: Int?
    public var lastLimit: Int?

    public init() {}

    public func fetchArticles(
        limit: Int = 20,
        offset: Int = 0,
        search: String? = nil,
        categoryKeyword: String? = nil
    ) async throws -> APIResponse<Article> {
        fetchArticlesCallCount += 1
        lastLimit = limit
        lastOffset = offset
        lastSearchQuery = search
        lastCategoryKeyword = categoryKeyword

        if shouldThrowError {
            throw errorToThrow
        }

        if let response = mockArticlesResponse {
            return response
        }

        return APIResponse<Article>(count: 0, next: nil, previous: nil, results: [])
    }

    public func fetchArticleDetail(id: Int) async throws -> Article {
        fetchArticleDetailCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        if let detail = mockArticleDetail {
            return detail
        }

        throw NetworkError.invalidResponse
    }
}
