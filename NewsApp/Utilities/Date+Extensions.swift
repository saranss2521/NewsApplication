import Foundation

public extension Date {
    /// Formats the date as "Feb 27, 2023"
    var formattedStandardDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: self)
    }

    /// Formats the date as a friendly relative string (e.g., "2 hours ago", "Yesterday", "3 days ago")
    var timeAgoDisplay: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Combined publish badge string (e.g. "Trending • 6 hours ago")
    func trendingFormatted(isFeatured: Bool = false) -> String {
        let relative = timeAgoDisplay
        if isFeatured {
            return "Trending • \(relative)"
        } else {
            return relative
        }
    }
}

public extension ISO8601DateFormatter {
    /// Custom ISO8601 formatter supporting optional fractional seconds
    static let spaceflightISO8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    static let spaceflightStandardISO8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}
