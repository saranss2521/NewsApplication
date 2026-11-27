import UIKit
import SwiftUI

/// Thread-safe in-memory cache for downloaded article images.
public final class ImageCacheService: @unchecked Sendable {
    public static let shared = ImageCacheService()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {
        // Limit cache size to avoid memory pressure (~100 images or 50MB)
        cache.countLimit = 150
        cache.totalCostLimit = 1024 * 1024 * 50
    }

    public func image(for url: URL) -> UIImage? {
        return cache.object(forKey: url as NSURL)
    }

    public func insertImage(_ image: UIImage, for url: URL) {
        let cost = Int(image.size.width * image.size.height * 4)
        cache.setObject(image, forKey: url as NSURL, cost: cost)
    }

    public func removeImage(for url: URL) {
        cache.removeObject(forKey: url as NSURL)
    }

    public func clear() {
        cache.removeAllObjects()
    }
}

/// Observable image loader actor for individual image views.
@MainActor
public final class ImageLoader: ObservableObject {
    @Published public var image: UIImage?
    @Published public var isLoading: Bool = false

    private var currentURL: URL?

    public init() {}

    public func load(from urlString: String?) async {
        guard let urlString = urlString, let url = URL(string: urlString) else {
            self.image = nil
            self.isLoading = false
            return
        }

        // Return immediately if already cached
        if let cached = ImageCacheService.shared.image(for: url) {
            self.image = cached
            self.isLoading = false
            return
        }

        self.currentURL = url
        self.isLoading = true

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode),
                  let loadedImage = UIImage(data: data) else {
                self.isLoading = false
                return
            }

            ImageCacheService.shared.insertImage(loadedImage, for: url)

            // Ensure we are setting image for the latest requested URL
            if self.currentURL == url {
                self.image = loadedImage
                self.isLoading = false
            }
        } catch {
            if self.currentURL == url {
                self.isLoading = false
            }
        }
    }
}
