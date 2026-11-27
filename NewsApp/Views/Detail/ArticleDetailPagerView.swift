import SwiftUI
import UIKit

/// Container view providing horizontal swipe navigation between articles with responsive navigation controls.
@MainActor
public struct ArticleDetailPagerView: View {
    @StateObject private var viewModel: ArticleDetailViewModel
    @StateObject private var bookmarkManager = BookmarkManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showCopiedAlert: Bool = false
    let initialArticle: Article
    var isSplitViewDetail: Bool

    public init(
        initialArticle: Article,
        articleList: [Article],
        isSplitViewDetail: Bool = false
    ) {
        self.initialArticle = initialArticle
        self.isSplitViewDetail = isSplitViewDetail
        self._viewModel = StateObject(
            wrappedValue: ArticleDetailViewModel(
                initialArticle: initialArticle,
                articleList: articleList
            )
        )
    }

    public var body: some View {
        ZStack(alignment: .top) {
            // Horizontal Pager TabView (Allows left/right swipe between articles)
            TabView(selection: $viewModel.selectedArticleId) {
                ForEach(viewModel.articles) { article in
                    ArticleDetailContentView(article: article)
                        .tag(article.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .top)
            .background(Color(UIColor.systemBackground))

            // Floating Navigation Bar matching mockup: [<]   [Bookmark] [...]
            navigationOverlayBar
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: initialArticle.id) { newId in
            viewModel.selectedArticleId = newId
        }
        .onChange(of: viewModel.selectedArticleId) { _ in
            triggerHaptic(style: .light)
        }
        .overlay(alignment: .bottom) {
            if showCopiedAlert {
                Text("Link Copied to Clipboard")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.8))
                    .cornerRadius(20)
                    .padding(.bottom, 40)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
    }

    // MARK: - Navigation Overlay Bar matching the design
    private var navigationOverlayBar: some View {
        HStack(alignment: .center) {
            // Back Button [<] (Shown only when not in iPad Split View detail)
            if !isSplitViewDetail {
                Button(action: {
                    triggerHaptic()
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.38))
                        .clipShape(Circle())
                }
            }

            Spacer()

            HStack(spacing: 12) {
                if let current = viewModel.currentArticle {
                    let isBookmarked = bookmarkManager.isBookmarked(articleId: current.id)

                    // Bookmark Button [Bookmark]
                    Button(action: {
                        triggerHaptic(style: .medium)
                        bookmarkManager.toggleBookmark(article: current)
                    }) {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(isBookmarked ? .yellow : .white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.38))
                            .clipShape(Circle())
                    }

                    // More Options Button [...]
                    Menu {
                        if let shareURL = URL(string: current.url) {
                            ShareLink(item: shareURL, subject: Text(current.title), message: Text(current.summary)) {
                                Label("Share Article", systemImage: "square.and.arrow.up")
                            }

                            Button(action: {
                                UIPasteboard.general.string = current.url
                                triggerNotificationHaptic(type: .success)
                                withAnimation { showCopiedAlert = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation { showCopiedAlert = false }
                                }
                            }) {
                                Label("Copy Link", systemImage: "doc.on.doc")
                            }

                            Link(destination: shareURL) {
                                Label("Open in Browser", systemImage: "safari")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.38))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .frame(maxWidth: .infinity)
    }
}
