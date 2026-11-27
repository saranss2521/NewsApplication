import XCTest
@testable import NewsApp

final class DateFormatterTests: XCTestCase {

    func testStandardDateFormatting() {
        var components = DateComponents()
        components.year = 2023
        components.month = 2
        components.day = 27
        components.hour = 10
        components.minute = 0

        let calendar = Calendar(identifier: .gregorian)
        guard let date = calendar.date(from: components) else {
            XCTFail("Failed to construct date")
            return
        }

        XCTAssertEqual(date.formattedStandardDate, "Feb 27, 2023")
    }

    func testTrendingFormatting() {
        let date = Date().addingTimeInterval(-3600) // 1 hour ago
        let trendingString = date.trendingFormatted(isFeatured: true)
        XCTAssertTrue(trendingString.starts(with: "Trending •"))
    }
}
