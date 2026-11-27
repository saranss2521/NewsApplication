import XCTest
@testable import NewsApp

final class ArticleDecodingTests: XCTestCase {

    func testDecodeSpaceflightAPIv4Response() throws {
        let jsonString = """
        {
            "count": 100,
            "next": "https://api.spaceflightnewsapi.net/v4/articles/?limit=20&offset=20",
            "previous": null,
            "results": [
                {
                    "id": 28100,
                    "title": "Starship Flight 4 Prepares For Historic Launch",
                    "url": "https://spacenews.com/starship-flight-4/",
                    "image_url": "https://images.unsplash.com/photo-1517976487541",
                    "news_site": "SpaceNews",
                    "summary": "SpaceX is preparing for the fourth test flight of Starship.",
                    "published_at": "2024-06-05T12:00:00Z",
                    "updated_at": "2024-06-05T14:30:00Z",
                    "featured": true,
                    "launches": [
                        {
                            "launch_id": "launch-12345",
                            "provider": "SpaceX"
                        }
                    ],
                    "events": [
                        {
                            "event_id": 999,
                            "provider": "NASA"
                        }
                    ]
                }
            ]
        }
        """

        let data = jsonString.data(using: .utf8)!
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let response = try decoder.decode(APIResponse<Article>.self, from: data)

        XCTAssertEqual(response.count, 100)
        XCTAssertEqual(response.results.count, 1)

        let article = response.results[0]
        XCTAssertEqual(article.id, 28100)
        XCTAssertEqual(article.title, "Starship Flight 4 Prepares For Historic Launch")
        XCTAssertEqual(article.newsSite, "SpaceNews")
        XCTAssertEqual(article.featured, true)
        XCTAssertEqual(article.launches?.first?.provider, "SpaceX")
        XCTAssertEqual(article.events?.first?.provider, "NASA")
    }

    func testArticleWithFractionalSecondsDateDecoding() throws {
        let jsonString = """
        {
            "id": 28101,
            "title": "NASA James Webb Telescopes Discovers Distant Galaxy",
            "url": "https://nasa.gov/webb-galaxy",
            "image_url": null,
            "news_site": "NASA",
            "summary": "JWST spots ultra-distant galaxy.",
            "published_at": "2024-06-05T12:00:00.123456Z",
            "featured": false
        }
        """

        let data = jsonString.data(using: .utf8)!
        let decoder = JSONDecoder()

        let formatterWithFraction = ISO8601DateFormatter()
        formatterWithFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        decoder.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)
            if let date = formatterWithFraction.date(from: str) {
                return date
            }
            return Date()
        }

        let article = try decoder.decode(Article.self, from: data)
        XCTAssertEqual(article.id, 28101)
        XCTAssertEqual(article.title, "NASA James Webb Telescopes Discovers Distant Galaxy")
        XCTAssertNil(article.imageUrl)
    }
}
