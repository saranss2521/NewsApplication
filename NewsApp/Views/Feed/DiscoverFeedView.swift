import SwiftUI

@MainActor
public struct DiscoverFeedView: View {

    @StateObject private var viewModel: NewsFeedViewModel
    @StateObject private var themeManager = ThemeManager.shared
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedArticle: Article?

    // MARK: - Initialization

    public init() {
        _viewModel = StateObject(
            wrappedValue: NewsFeedViewModel()
        )
    }

    public init(viewModel: NewsFeedViewModel) {
        _viewModel = StateObject(
            wrappedValue: viewModel
        )
    }

    // MARK: - Body

    public var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let isGrid = false

                VStack(spacing: 0) {

                    // Header with Search Bar (constrained for wide screens)
                    SearchHeaderView(
                        searchText: $viewModel.searchText,
                        onSearchSubmit: {
                            viewModel.submitSearch()
                        },
                        onClear: {
                            viewModel.clearSearch()
                        }
                    )
                    .frame(maxWidth: 800)

                    // Category Filter Pills
                    CategoryPillsView(
                        selectedCategory: viewModel.selectedCategory,
                        onSelectCategory: { category in
                            viewModel.selectCategory(category)
                        }
                    )
                    .frame(maxWidth: 800)
                    .padding(.bottom, 8)

                    Divider()
                        .opacity(0.4)

                    // Main Content Area
                    ZStack {
                        switch viewModel.state {

                        case .idle, .loading:
                            ScrollView {
                                FeedLoadingSkeletonView(isGrid: isGrid)
                                    .padding(.top, 12)
                            }
                            .disabled(true)

                        case .error(let message):
                            ScrollView {
                                ErrorStateView(
                                    errorMessage: message
                                ) {
                                    Task {
                                        await viewModel.loadInitialArticles()
                                    }
                                }
                            }
                            .refreshable {
                                await viewModel.refresh()
                            }

                        case .empty:
                            ScrollView {
                                EmptyStateView(
                                    title: "No Articles Found",
                                    message: viewModel.searchText.isEmpty
                                        ? "No news available in this category currently."
                                        : "No results found for \"\(viewModel.searchText)\". Only matching articles will appear here.",
                                    buttonTitle: viewModel.searchText.isEmpty
                                        ? "View All News"
                                        : "Clear Search",
                                    action: {
                                        if !viewModel.searchText.isEmpty {
                                            viewModel.clearSearch()
                                        } else {
                                            viewModel.selectCategory(.all)
                                        }
                                    }
                                )
                            }
                            .refreshable {
                                await viewModel.refresh()
                            }

                        case .loaded:
                            articleContentView(width: geometry.size.width, isGrid: isGrid)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {

                    // Dark / Light Theme Toggle
                    Button {
                        triggerHaptic(style: .medium)

                        withAnimation(.easeInOut(duration: 0.25)) {
                            themeManager.toggleTheme()
                        }
                    } label: {
                        Image(
                            systemName: themeManager.isDarkMode
                                ? "sun.max.fill"
                                : "moon.fill"
                        )
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(
                            themeManager.isDarkMode
                                ? .yellow
                                : AppTheme.primaryBlue
                        )
                        .frame(width: 32, height: 32)
                    }
                    .accessibilityLabel("Toggle Theme")

                    // Saved / Bookmarks
                    NavigationLink(
                        destination: BookmarksView()
                    ) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.primaryBlue)
                            .frame(width: 32, height: 32)
                    }
                    .accessibilityLabel("Saved Articles")
                }
            }
            .task {
                if viewModel.state == .idle {
                    await viewModel.loadInitialArticles()
                }
            }
        }
    }

    // MARK: - Responsive Article Content View

    @ViewBuilder
    private func articleContentView(width: CGFloat, isGrid: Bool) -> some View {
        ScrollView {
            if isGrid {
                // Adaptive Multi-Column Grid (Landscape iPhone, iPad & Wide screens)
                let columns = DeviceLayout.adaptiveColumns(for: width)
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(viewModel.articles) { article in
                        NavigationLink(
                            destination: ArticleDetailPagerView(
                                initialArticle: article,
                                articleList: viewModel.articles
                            )
                        ) {
                            ArticleRowView(article: article, isGridCard: true)
                        }
                        .buttonStyle(PlainNavigationButtonStyle())
                        .onAppear {
                            Task {
                                await viewModel.loadMoreIfNeeded(currentItem: article)
                            }
                        }
                    }
                }
                .padding(.horizontal, AppTheme.paddingMedium)
                .padding(.top, 12)
                .padding(.bottom, 24)

                if viewModel.isLoadingMore {
                    paginationLoadingView
                }
            } else {
                // Symmetrical Single Column List (Portrait iPhone)
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.articles) { article in
                        NavigationLink(
                            destination: ArticleDetailPagerView(
                                initialArticle: article,
                                articleList: viewModel.articles
                            )
                        ) {
                            ArticleRowView(article: article, isGridCard: false)
                        }
                        .buttonStyle(PlainNavigationButtonStyle())
                        .onAppear {
                            Task {
                                await viewModel.loadMoreIfNeeded(currentItem: article)
                            }
                        }

                        Divider()
                            .padding(.horizontal, AppTheme.paddingMedium)
                            .opacity(0.3)
                    }

                    if viewModel.isLoadingMore {
                        paginationLoadingView
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var paginationLoadingView: some View {
        HStack {
            Spacer()
            ProgressView()
                .padding(.vertical, 16)
            Spacer()
        }
    }
}

// MARK: - Plain Navigation Button Style

/// Custom button style to avoid opacity change on tap in navigation lists.
struct PlainNavigationButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1.0)
            .animation(
                .easeInOut(duration: 0.15),
                value: configuration.isPressed
            )
    }
}
