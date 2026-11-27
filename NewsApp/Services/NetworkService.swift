import Foundation

/// Errors that can occur during network requests.
public enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(String)
    case networkFailure(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "Received an unexpected response from the server."
        case .httpError(let code):
            return "Server responded with status code: \(code)."
        case .decodingError(let msg):
            return "Failed to parse data from server: \(msg)"
        case .networkFailure(let msg):
            return "Network connection failed: \(msg)"
        }
    }
}

/// Network service contract for dependency injection and mocking in tests.
public protocol NetworkServiceProtocol: Sendable {
    func fetchArticles(limit: Int, offset: Int, search: String?, categoryKeyword: String?) async throws -> APIResponse<Article>
    func fetchArticleDetail(id: Int) async throws -> Article
}

/// Production implementation of NetworkService using URLSession and modern async/await.
public final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()

        // Configure resilient date decoding strategy for Spaceflight API ISO8601 variations
        let formatterWithFraction = ISO8601DateFormatter()
        formatterWithFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let formatterStandard = ISO8601DateFormatter()
        formatterStandard.formatOptions = [.withInternetDateTime]

        let fallbackFormatter = DateFormatter()
        fallbackFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ"
        fallbackFormatter.locale = Locale(identifier: "en_US_POSIX")

        decoder.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            if let date = formatterWithFraction.date(from: dateString) {
                return date
            }
            if let date = formatterStandard.date(from: dateString) {
                return date
            }
            if let date = fallbackFormatter.date(from: dateString) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot decode date string: \(dateString)"
            )
        }
    }

    public func fetchArticles(
        limit: Int = 20,
        offset: Int = 0,
        search: String? = nil,
        categoryKeyword: String? = nil
    ) async throws -> APIResponse<Article> {
        guard let url = APIEndpoint.articles(limit: limit, offset: offset, search: search, categoryKeyword: categoryKeyword).url else {
            throw NetworkError.invalidURL
        }

        return try await performRequest(url: url)
    }

    public func fetchArticleDetail(id: Int) async throws -> Article {
        guard let url = APIEndpoint.articleDetail(id: id).url else {
            throw NetworkError.invalidURL
        }

        return try await performRequest(url: url)
    }

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.networkFailure(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error.localizedDescription)
        }
    }
}
