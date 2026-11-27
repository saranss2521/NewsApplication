import Foundation

/// API Endpoint builder for the Spaceflight News API v4.
public enum APIEndpoint {
    case articles(limit: Int, offset: Int, search: String?, categoryKeyword: String?)
    case articleDetail(id: Int)

    private static let baseURL = "https://api.spaceflightnewsapi.net/v4"

    public var url: URL? {
        switch self {
        case .articles(let limit, let offset, let search, let categoryKeyword):
            var components = URLComponents(string: "\(Self.baseURL)/articles/")
            var queryItems = [
                URLQueryItem(name: "limit", value: "\(limit)"),
                URLQueryItem(name: "offset", value: "\(offset)")
            ]

            // If user entered a search query, use search parameter (searches title and summary)
            if let search = search, !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                queryItems.append(URLQueryItem(name: "search", value: search.trimmingCharacters(in: .whitespacesAndNewlines)))
            } else if let keyword = categoryKeyword, !keyword.isEmpty {
                // If a category pill is active, search title_contains or summary_contains
                queryItems.append(URLQueryItem(name: "title_contains", value: keyword))
            }

            components?.queryItems = queryItems
            return components?.url

        case .articleDetail(let id):
            return URL(string: "\(Self.baseURL)/articles/\(id)/")
        }
    }
}
