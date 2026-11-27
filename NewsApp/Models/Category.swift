import Foundation

/// Filter categories for news articles, matching the discover filter pills.
public enum NewsCategory: String, CaseIterable, Identifiable, Sendable {
    case all = "All"
    case spacex = "SpaceX"
    case nasa = "NASA"
    case esa = "ESA"
    case astronomy = "Astronomy"
    case commercial = "Commercial"
    case rocketLab = "Rocket Lab"
    case mars = "Mars"
    case artemis = "Artemis"

    public var id: String { rawValue }

    /// Search keyword used when filtering API requests for this category.
    public var searchKeyword: String? {
        switch self {
        case .all:
            return nil
        case .spacex:
            return "SpaceX"
        case .nasa:
            return "NASA"
        case .esa:
            return "ESA"
        case .astronomy:
            return "Astronomy"
        case .commercial:
            return "Commercial"
        case .rocketLab:
            return "Rocket Lab"
        case .mars:
            return "Mars"
        case .artemis:
            return "Artemis"
        }
    }

    /// System SF Symbol icon representation for this category.
    public var iconName: String {
        switch self {
        case .all:
            return "newspaper.fill"
        case .spacex:
            return "paperplane.fill"
        case .nasa:
            return "globe.americas.fill"
        case .esa:
            return "globe.europe.africa.fill"
        case .astronomy:
            return "sparkles"
        case .commercial:
            return "building.2.fill"
        case .rocketLab:
            return "airplane"
        case .mars:
            return "sun.max.fill"
        case .artemis:
            return "moon.stars.fill"
        }
    }
}
