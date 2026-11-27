import SwiftUI

/// Asynchronously loads and caches images with strict frame containment, clipping, and placeholders.
public struct CachedAsyncImageView: View {
    let urlString: String?
    let contentMode: ContentMode

    @StateObject private var loader = ImageLoader()

    public init(urlString: String?, contentMode: ContentMode = .fill) {
        self.urlString = urlString
        self.contentMode = contentMode
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let image = loader.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                } else if loader.isLoading {
                    ZStack {
                        Color(UIColor.secondarySystemFill)
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .secondary))
                            .scaleEffect(0.75)
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    // Fallback placeholder
                    ZStack {
                        Color(UIColor.tertiarySystemFill)
                        Image(systemName: "photo.fill")
                            .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.28))
                            .foregroundColor(Color.secondary.opacity(0.5))
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
        }
        .clipped()
        .task(id: urlString) {
            await loader.load(from: urlString)
        }
    }
}
