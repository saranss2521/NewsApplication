import Foundation

/// Generic envelope response from Spaceflight News API v4.
public struct APIResponse<T: Codable & Sendable>: Codable, Sendable {
    public let count: Int
    public let next: String?
    public let previous: String?
    public let results: [T]

    public init(count: Int, next: String?, previous: String?, results: [T]) {
        self.count = count
        self.next = next
        self.previous = previous
        self.results = results
    }
}
