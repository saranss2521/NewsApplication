import SwiftUI

/// Top header view with "Discover" title, subtitle, and responsive search bar with instant submit and clear.
public struct SearchHeaderView: View {
    @Binding var searchText: String
    var onSearchSubmit: (() -> Void)? = nil
    var onClear: (() -> Void)? = nil

    @FocusState private var isSearchFocused: Bool

    public init(
        searchText: Binding<String>,
        onSearchSubmit: (() -> Void)? = nil,
        onClear: (() -> Void)? = nil
    ) {
        self._searchText = searchText
        self.onSearchSubmit = onSearchSubmit
        self.onClear = onClear
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Title and subtitle
            VStack(alignment: .leading, spacing: 4) {
                Text("Discover")
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .foregroundColor(AppTheme.textPrimary)

                Text("News from all around the world")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.horizontal, AppTheme.paddingMedium)

            // Search Bar Input
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)

                    TextField("Search news, rockets, missions...", text: $searchText)
                        .font(.system(size: 15))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .submitLabel(.search)
                        .focused($isSearchFocused)
                        .onSubmit {
                            onSearchSubmit?()
                        }

                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            triggerHaptic()
                            onClear?()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(AppTheme.searchBarBackground)
                .cornerRadius(12)
            }
            .padding(.horizontal, AppTheme.paddingMedium)
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
    }
}
