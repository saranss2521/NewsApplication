import SwiftUI

/// Skeleton placeholder views shown during initial feed loading, supporting both list and grid layouts.
public struct FeedLoadingSkeletonView: View {
    var isGrid: Bool

    public init(isGrid: Bool = false) {
        self.isGrid = isGrid
    }

    public var body: some View {
        if isGrid {
            gridSkeletonView
        } else {
            listSkeletonView
        }
    }

    // MARK: - List Mode Skeleton
    private var listSkeletonView: some View {
        VStack(spacing: 16) {
            ForEach(0..<6, id: \.self) { _ in
                HStack(alignment: .top, spacing: 14) {
                    // Image placeholder
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(UIColor.secondarySystemFill))
                        .frame(width: 96, height: 96)
                        .shimmering()

                    // Text placeholders
                    VStack(alignment: .leading, spacing: 10) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(UIColor.secondarySystemFill))
                            .frame(width: 70, height: 12)
                            .shimmering()

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(UIColor.secondarySystemFill))
                            .frame(maxWidth: .infinity, maxHeight: 16)
                            .shimmering()

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(UIColor.secondarySystemFill))
                            .frame(width: 160, height: 16)
                            .shimmering()

                        Spacer()

                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(UIColor.secondarySystemFill))
                                .frame(width: 20, height: 20)
                                .shimmering()

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(UIColor.secondarySystemFill))
                                .frame(width: 110, height: 12)
                                .shimmering()
                        }
                    }
                    .frame(height: 96)
                }
                .padding(.horizontal, AppTheme.paddingMedium)
                .padding(.vertical, 8)
            }
        }
    }

    // MARK: - Grid Mode Skeleton (for iPhone Landscape & iPad)
    private var gridSkeletonView: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
            ForEach(0..<6, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 10) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(UIColor.secondarySystemFill))
                        .frame(maxWidth: .infinity)
                        .frame(height: 135)
                        .shimmering()

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(UIColor.secondarySystemFill))
                        .frame(width: 80, height: 12)
                        .shimmering()

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(UIColor.secondarySystemFill))
                        .frame(maxWidth: .infinity, maxHeight: 16)
                        .shimmering()

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(UIColor.secondarySystemFill))
                        .frame(width: 180, height: 14)
                        .shimmering()

                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(UIColor.secondarySystemFill))
                            .frame(width: 20, height: 20)
                            .shimmering()

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(UIColor.secondarySystemFill))
                            .frame(width: 100, height: 12)
                            .shimmering()
                    }
                    .padding(.top, 4)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(UIColor.secondarySystemBackground))
                )
            }
        }
        .padding(.horizontal, AppTheme.paddingMedium)
    }
}
