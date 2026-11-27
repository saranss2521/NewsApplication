import SwiftUI

/// Feed row/card representing an individual news article with support for row and grid layouts.
public struct ArticleRowView: View {
    let article: Article
    var isGridCard: Bool

    public init(article: Article, isGridCard: Bool = false) {
        self.article = article
        self.isGridCard = isGridCard
    }

    public var body: some View {
        if isGridCard {
            gridCardView
        } else {
            rowView
        }
    }

    // MARK: - Single Column Row Layout
    private var rowView: some View {
        HStack(alignment: .center, spacing: 14) {
            // Fixed 96x96 square thumbnail on the left
            CachedAsyncImageView(urlString: article.imageUrl, contentMode: .fill)
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)

            // Content column on the right
            VStack(alignment: .leading, spacing: 5) {
                // Category / Tag
                Text(categoryTagText)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(AppTheme.primaryBlue)
                    .textCase(.uppercase)
                    .lineLimit(1)

                // Article Title
                Text(article.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                // Publisher Avatar & Date info
                NewsSiteBadgeView(
                    siteName: article.newsSite,
                    dateText: article.publishedAt.formattedStandardDate,
                    showVerifiedBadge: false,
                    size: .small
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 96)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, AppTheme.paddingMedium)
        .background(Color(UIColor.systemBackground))
        .contentShape(Rectangle())
    }

    // MARK: - Multi-Column Grid Card Layout (for iPhone Landscape & iPad)
    private var gridCardView: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Card Image
            CachedAsyncImageView(urlString: article.imageUrl, contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 135)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)

            // Category / Tag
            Text(categoryTagText)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppTheme.primaryBlue)
                .textCase(.uppercase)
                .lineLimit(1)

            // Article Title
            Text(article.title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            // Publisher Avatar & Date info
            NewsSiteBadgeView(
                siteName: article.newsSite,
                dateText: article.publishedAt.formattedStandardDate,
                showVerifiedBadge: false,
                size: .small
            )
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(UIColor.secondarySystemBackground))
                .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)
        )
        .contentShape(Rectangle())
    }

    private var categoryTagText: String {
        if let launch = article.launches?.first {
            return launch.provider
        }
        return article.newsSite
    }
}
