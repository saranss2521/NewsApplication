import SwiftUI

/// Adaptive container handling both iPhone and iPad layouts cleanly with theme toggle.
@MainActor
public struct AdaptiveMainView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @StateObject private var viewModel = NewsFeedViewModel()
    @StateObject private var themeManager = ThemeManager.shared
    @State private var selectedArticleId: Int?
    @State private var columnVisibility = NavigationSplitViewVisibility.all

    public init() {}

    public var body: some View {
        if DeviceLayout.isPad || (horizontalSizeClass == .regular && verticalSizeClass == .regular) {
            // iPad Split View Layout
            NavigationSplitView(columnVisibility: $columnVisibility) {
                VStack(spacing: 0) {
                    SearchHeaderView(
                        searchText: $viewModel.searchText,
                        onSearchSubmit: { viewModel.submitSearch() },
                        onClear: { viewModel.clearSearch() }
                    )

                    CategoryPillsView(
                        selectedCategory: viewModel.selectedCategory,
                        onSelectCategory: { viewModel.selectCategory($0) }
                    )
                    .padding(.bottom, 8)

                    Divider()
                        .opacity(0.4)

                    switch viewModel.state {
                    case .idle, .loading:
                        ScrollView {
                            FeedLoadingSkeletonView(isGrid: false)
                                .padding(.top, 12)
                        }
                    case .error(let msg):
                        ErrorStateView(errorMessage: msg) {
                            Task { await viewModel.loadInitialArticles() }
                        }
                    case .empty:
                        EmptyStateView(
                            title: "No Articles Found",
                            message: viewModel.searchText.isEmpty
                                ? "No news available in this category currently."
                                : "No results found for \"\(viewModel.searchText)\".",
                            buttonTitle: "Clear Filter",
                            action: {
                                viewModel.clearSearch()
                                viewModel.selectCategory(.all)
                            }
                        )
                    case .loaded:
                        sidebarArticleListView
                    }
                }
                .navigationTitle("Spaceflight News")
                .navigationSplitViewColumnWidth(min: 320, ideal: 380, max: 460)
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        // Theme Toggle
                        Button(action: {
                            triggerHaptic(style: .medium)
                            withAnimation(.easeInOut(duration: 0.25)) {
                                themeManager.toggleTheme()
                            }
                        }) {
                            Image(systemName: themeManager.isDarkMode ? "sun.max.fill" : "moon.fill")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(themeManager.isDarkMode ? .yellow : AppTheme.primaryBlue)
                        }

                        // Bookmarks
                        NavigationLink(destination: BookmarksView()) {
                            Image(systemName: "bookmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AppTheme.primaryBlue)
                        }
                    }
                }
                .task {
                    if viewModel.state == .idle {
                        await viewModel.loadInitialArticles()
                    }
                }
                .onChange(of: viewModel.articles) { articles in
                    if selectedArticleId == nil, let first = articles.first {
                        selectedArticleId = first.id
                    }
                }
            } detail: {
                if let selectedId = selectedArticleId,
                   let selectedArticle = viewModel.articles.first(where: { $0.id == selectedId }) {
                    ArticleDetailPagerView(
                        initialArticle: selectedArticle,
                        articleList: viewModel.articles,
                        isSplitViewDetail: true
                    )
                    .id(selectedId)
                } else if let firstArticle = viewModel.articles.first {
                    ArticleDetailPagerView(
                        initialArticle: firstArticle,
                        articleList: viewModel.articles,
                        isSplitViewDetail: true
                    )
                    .id(firstArticle.id)
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "newspaper")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary.opacity(0.6))
                        Text("Select an article to view details")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(UIColor.systemBackground))
                }
            }
        } else {
            // iPhone Standard Adaptive Navigation Feed
            DiscoverFeedView(viewModel: viewModel)
        }
    }

    // MARK: - iPad Sidebar Article List
    private var sidebarArticleListView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.articles) { article in
                    let isSelected = article.id == selectedArticleId

                    Button(action: {
                        triggerHaptic(style: .light)
                        selectedArticleId = article.id
                    }) {
                        ArticleRowView(article: article, isGridCard: false)
                            .background(
                                isSelected
                                    ? AppTheme.primaryBlue.opacity(0.10)
                                    : Color(UIColor.systemBackground)
                            )
                            .overlay(
                                HStack {
                                    if isSelected {
                                        Rectangle()
                                            .fill(AppTheme.primaryBlue)
                                            .frame(width: 4)
                                    }
                                    Spacer()
                                }
                            )
                    }
                    .buttonStyle(.plain)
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
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding(.vertical, 16)
                        Spacer()
                    }
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}
