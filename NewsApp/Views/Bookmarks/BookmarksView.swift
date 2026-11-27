import SwiftUI

/// View displaying bookmarked/saved articles with responsive list and grid presentations.
@MainActor
public struct BookmarksView: View {
    @StateObject private var bookmarkManager = BookmarkManager.shared
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    public init() {}

    public var body: some View {
        GeometryReader { geometry in
            let isGrid = false

            Group {
                if bookmarkManager.bookmarkedArticles.isEmpty {
                    EmptyStateView(
                        title: "No Saved Articles",
                        message: "Articles you bookmark will appear here for easy and offline access.",
                        buttonTitle: nil,
                        action: nil
                    )
                } else if isGrid {
                    // Multi-Column Grid for Landscape & iPad
                    ScrollView {
                        let columns = DeviceLayout.adaptiveColumns(for: geometry.size.width)
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(bookmarkManager.bookmarkedArticles) { article in
                                NavigationLink(destination: ArticleDetailPagerView(
                                    initialArticle: article,
                                    articleList: bookmarkManager.bookmarkedArticles
                                )) {
                                    ArticleRowView(article: article, isGridCard: true)
                                }
                                .buttonStyle(PlainNavigationButtonStyle())
                                .contextMenu {
                                    Button(role: .destructive) {
                                        triggerHaptic(style: .medium)
                                        bookmarkManager.removeBookmark(articleId: article.id)
                                    } label: {
                                        Label("Remove Bookmark", systemImage: "bookmark.slash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.paddingMedium)
                        .padding(.vertical, 16)
                    }
                } else {
                    // Single-column List for iPhone Portrait
                    List {
                        ForEach(bookmarkManager.bookmarkedArticles) { article in
                            NavigationLink(destination: ArticleDetailPagerView(
                                initialArticle: article,
                                articleList: bookmarkManager.bookmarkedArticles
                            )) {
                                ArticleRowView(article: article, isGridCard: false)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let article = bookmarkManager.bookmarkedArticles[index]
                                bookmarkManager.removeBookmark(articleId: article.id)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .navigationTitle("Saved Articles")
        .navigationBarTitleDisplayMode(.inline)
    }
}
