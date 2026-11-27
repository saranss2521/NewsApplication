import Foundation

/// Represents a single article from the Spaceflight News API v4.
public struct Article: Identifiable, Codable, Hashable, Sendable {
    public let id: Int
    public let title: String
    public let url: String
    public let imageUrl: String?
    public let newsSite: String
    public let summary: String
    public let publishedAt: Date
    public let updatedAt: Date?
    public let featured: Bool
    public let launches: [LaunchInfo]?
    public let events: [EventInfo]?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case url
        case imageUrl = "image_url"
        case newsSite = "news_site"
        case summary
        case publishedAt = "published_at"
        case updatedAt = "updated_at"
        case featured
        case launches
        case events
    }

    public init(
        id: Int,
        title: String,
        url: String,
        imageUrl: String?,
        newsSite: String,
        summary: String,
        publishedAt: Date,
        updatedAt: Date? = nil,
        featured: Bool = false,
        launches: [LaunchInfo]? = nil,
        events: [EventInfo]? = nil
    ) {
        self.id = id
        self.title = title
        self.url = url
        self.imageUrl = imageUrl
        self.newsSite = newsSite
        self.summary = summary
        self.publishedAt = publishedAt
        self.updatedAt = updatedAt
        self.featured = featured
        self.launches = launches
        self.events = events
    }
}

/// Information about a launch associated with an article.
public struct LaunchInfo: Codable, Hashable, Sendable {
    public let launchId: String
    public let provider: String

    enum CodingKeys: String, CodingKey {
        case launchId = "launch_id"
        case provider
    }

    public init(launchId: String, provider: String) {
        self.launchId = launchId
        self.provider = provider
    }
}

/// Information about an event associated with an article.
public struct EventInfo: Codable, Hashable, Sendable {
    public let eventId: Int
    public let provider: String

    enum CodingKeys: String, CodingKey {
        case eventId = "event_id"
        case provider
    }

    public init(eventId: Int, provider: String) {
        self.eventId = eventId
        self.provider = provider
    }
}
