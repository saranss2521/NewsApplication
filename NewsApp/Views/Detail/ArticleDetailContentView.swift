import SwiftUI

/// Detailed content view for a single article with responsive layouts for iPhone portrait, iPhone landscape, and iPad.
@MainActor
public struct ArticleDetailContentView: View {
    let article: Article

    @StateObject private var bookmarkManager = BookmarkManager.shared
    @State private var showingSafariSheet: Bool = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    public init(article: Article) {
        self.article = article
    }

    public var body: some View {
        GeometryReader { geometry in
            let isLandscapePhone = verticalSizeClass == .compact
            let isPad = DeviceLayout.isPad || (horizontalSizeClass == .regular && verticalSizeClass == .regular)

            if isLandscapePhone {
                // iPhone Landscape Side-by-Side Layout
                landscapePhoneLayout(geometry: geometry)
            } else if isPad {
                // iPad Layout (Centered, reading-optimized max width)
                iPadLayout(geometry: geometry)
            } else {
                // iPhone Portrait Full-Bleed Layout
                portraitPhoneLayout(geometry: geometry)
            }
        }
        .background(Color(UIColor.systemBackground))
    }

    // MARK: - iPhone Portrait Layout
    private func portraitPhoneLayout(geometry: GeometryProxy) -> some View {
        let screenWidth = geometry.size.width
        let heroHeight: CGFloat = min(max(geometry.size.height * 0.50, 360), 440)

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Top Hero Section
                heroSection(width: screenWidth, height: heroHeight, isPad: false)

                // Bottom Content Card with Large Rounded Top Corners
                contentCard(isPad: false, maxWidth: .infinity)
                    .offset(y: -28) // Overlap hero image with curved top
            }
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - iPhone Landscape Side-by-Side Split Layout
    private func landscapePhoneLayout(geometry: GeometryProxy) -> some View {
        let totalWidth = geometry.size.width
        let heroWidth = min(max(totalWidth * 0.42, 280), 420)
        let contentWidth = totalWidth - heroWidth

        return HStack(spacing: 0) {
            // Left Hero Column (Image + Overlay Headline)
            heroSection(width: heroWidth, height: geometry.size.height, isPad: false, isCompact: true)
                .frame(width: heroWidth, height: geometry.size.height)

            // Right Story Scroll Column
            ScrollView(showsIndicators: true) {
                VStack(alignment: .leading, spacing: 18) {
                    publisherHeaderView
                        .padding(.top, 16)

                    articleBodyText

                    if let launches = article.launches, !launches.isEmpty {
                        launchesSection(launches: launches)
                    }

                    readFullStoryButton
                        .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: contentWidth, height: geometry.size.height)
            .background(Color(UIColor.systemBackground))
        }
        .ignoresSafeArea(edges: [.top, .bottom])
    }

    // MARK: - iPad Layout (Centered Reading Card)
    private func iPadLayout(geometry: GeometryProxy) -> some View {
        let screenWidth = geometry.size.width
        let heroHeight: CGFloat = 440
        let contentMaxWidth: CGFloat = min(screenWidth - 48, 760)

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Top Hero Section
                heroSection(width: screenWidth, height: heroHeight, isPad: true)

                // Centered Content Card
                contentCard(isPad: true, maxWidth: contentMaxWidth)
                    .offset(y: -28)
            }
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Hero Section
    private func heroSection(width: CGFloat, height: CGFloat, isPad: Bool, isCompact: Bool = false) -> some View {
        ZStack(alignment: .bottomLeading) {
            // Hero Image
            CachedAsyncImageView(urlString: article.imageUrl)
                .frame(width: width, height: height)
                .clipped()

            // Smooth Multi-stop Dark Gradient Scrim
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color.black.opacity(0.55), location: 0.0),
                    .init(color: Color.black.opacity(0.15), location: 0.35),
                    .init(color: Color.black.opacity(0.55), location: 0.65),
                    .init(color: Color.black.opacity(0.95), location: 1.0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: width, height: height)

            // Overlaid Header Elements
            VStack(alignment: .leading, spacing: isCompact ? 8 : 12) {
                // Category Pill Badge
                Text(categoryName)
                    .font(.system(size: isCompact ? 11 : 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, isCompact ? 12 : 16)
                    .padding(.vertical, isCompact ? 5 : 7)
                    .background(AppTheme.primaryBlue)
                    .cornerRadius(AppTheme.cornerRadiusPill)

                // Large Article Headline
                Text(article.title)
                    .font(.system(size: isPad ? 28 : (isCompact ? 18 : 23), weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(isCompact ? 4 : 4)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)

                // Trending & Published Time
                HStack(spacing: 6) {
                    Text(article.publishedAt.trendingFormatted(isFeatured: article.featured))
                        .font(.system(size: isCompact ? 12 : 14, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.85))
                }
            }
            .padding(.horizontal, isPad ? 36 : (isCompact ? 16 : 24))
            .padding(.bottom, isCompact ? 24 : 48) // Clearance for overlapping card in portrait
            .frame(maxWidth: isPad ? 760 : .infinity, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(width: width, height: height)
    }

    // MARK: - Content Card
    private func contentCard(isPad: Bool, maxWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            publisherHeaderView
                .padding(.top, 8)

            // Article Paragraphs
            articleBodyText

            // Related Launches / Missions tags if present
            if let launches = article.launches, !launches.isEmpty {
                launchesSection(launches: launches)
            }

            // Read Full Story External Button
            readFullStoryButton
        }
        .padding(.horizontal, isPad ? 32 : 24)
        .padding(.top, 28)
        .padding(.bottom, 80)
        .frame(maxWidth: maxWidth)
        .background(
            Color(UIColor.systemBackground)
                .clipShape(CustomTopCornersShape(radius: 32))
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: -4)
        )
    }

    // MARK: - Publisher Header
    private var publisherHeaderView: some View {
        HStack(spacing: 12) {
            // Circular Logo / Initial
            ZStack {
                Circle()
                    .fill(avatarColor(for: article.newsSite))
                    .frame(width: 44, height: 44)

                Text(article.newsSite.prefix(1).uppercased())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }

            // Publisher Name & Verified Seal
            HStack(spacing: 6) {
                Text(article.newsSite)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.primaryBlue)
            }

            Spacer()
        }
    }

    // MARK: - Read Full Story Button
    @ViewBuilder
    private var readFullStoryButton: some View {
        if let articleURL = URL(string: article.url) {
            Button(action: {
                triggerHaptic()
                showingSafariSheet = true
            }) {
                HStack {
                    Text("Read Full Story on \(article.newsSite)")
                        .font(.system(size: 16, weight: .bold))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 16)
                .background(AppTheme.primaryBlue)
                .cornerRadius(16)
                .shadow(color: AppTheme.primaryBlue.opacity(0.28), radius: 10, x: 0, y: 5)
            }
            .padding(.top, 8)
            .sheet(isPresented: $showingSafariSheet) {
                SafariWebView(url: articleURL)
                    .ignoresSafeArea()
            }
        }
    }

    // MARK: - Article Paragraphs
    private var articleBodyText: some View {
        VStack(alignment: .leading, spacing: 18) {
            let paragraphs = article.summary.components(separatedBy: "\n\n").filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

            if paragraphs.count > 1 {
                ForEach(paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.system(size: 16, weight: .regular))
                        .lineSpacing(7)
                        .foregroundColor(AppTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(article.summary)
                    .font(.system(size: 16, weight: .regular))
                    .lineSpacing(7)
                    .foregroundColor(AppTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Missions & Launches Section
    private func launchesSection(launches: [LaunchInfo]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Related Missions & Launches")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(launches, id: \.launchId) { launch in
                        HStack(spacing: 6) {
                            Image(systemName: "rocket.fill")
                                .font(.system(size: 12))
                            Text(launch.provider)
                                .font(.system(size: 13, weight: .medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(AppTheme.primaryBlue.opacity(0.12))
                        .foregroundColor(AppTheme.primaryBlue)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(.top, 4)
    }

    private var categoryName: String {
        if let launch = article.launches?.first {
            return launch.provider
        }
        return article.newsSite
    }

    private func avatarColor(for name: String) -> Color {
        let hash = abs(name.hashValue)
        let colors: [Color] = [
            Color(red: 0.85, green: 0.15, blue: 0.15),
            Color(red: 0.12, green: 0.44, blue: 0.98),
            Color(red: 0.15, green: 0.70, blue: 0.45),
            Color(red: 0.90, green: 0.55, blue: 0.15),
            Color(red: 0.55, green: 0.30, blue: 0.85)
        ]
        return colors[hash % colors.count]
    }
}
