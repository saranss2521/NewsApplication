import SwiftUI

/// Horizontal scrollable category pill bar matching the UI design.
public struct CategoryPillsView: View {
    let categories: [NewsCategory]
    let selectedCategory: NewsCategory
    let onSelectCategory: (NewsCategory) -> Void

    public init(
        categories: [NewsCategory] = NewsCategory.allCases,
        selectedCategory: NewsCategory,
        onSelectCategory: @escaping (NewsCategory) -> Void
    ) {
        self.categories = categories
        self.selectedCategory = selectedCategory
        self.onSelectCategory = onSelectCategory
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories) { category in
                    let isSelected = category == selectedCategory
                    Button(action: {
                        triggerHaptic(style: .light)
                        onSelectCategory(category)
                    }) {
                        HStack(spacing: 6) {
                            Text(category.rawValue)
                                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(isSelected ? AppTheme.primaryBlue : AppTheme.pillBackground)
                        .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                        .cornerRadius(AppTheme.cornerRadiusPill)
                    }
                    .buttonStyle(.plain)
                    .animation(.easeInOut(duration: 0.2), value: isSelected)
                }
            }
            .padding(.horizontal, AppTheme.paddingMedium)
            .padding(.vertical, 4)
        }
    }
}
