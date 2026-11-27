import SwiftUI

/// Publisher badge displaying publisher logo/avatar, verified tick, and name.
public struct NewsSiteBadgeView: View {
    let siteName: String
    let dateText: String?
    let showVerifiedBadge: Bool
    let size: BadgeSize

    public enum BadgeSize {
        case small
        case large
    }

    public init(
        siteName: String,
        dateText: String? = nil,
        showVerifiedBadge: Bool = true,
        size: BadgeSize = .small
    ) {
        self.siteName = siteName
        self.dateText = dateText
        self.showVerifiedBadge = showVerifiedBadge
        self.size = size
    }

    public var body: some View {
        HStack(spacing: size == .small ? 6 : 10) {
            // Publisher Icon Avatar
            ZStack {
                Circle()
                    .fill(avatarColor(for: siteName))
                    .frame(width: size == .small ? 22 : 36, height: size == .small ? 22 : 36)

                Text(siteName.prefix(1).uppercased())
                    .font(size == .small ? .system(size: 11, weight: .bold) : .system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }

            // Site name & Verified tick
            HStack(spacing: 4) {
                Text(siteName)
                    .font(size == .small ? .system(size: 12, weight: .semibold) : .system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)

                if showVerifiedBadge {
                    Image(systemName: "checkmark.seal.fill")
                        .font(size == .small ? .system(size: 11) : .system(size: 14))
                        .foregroundColor(AppTheme.primaryBlue)
                }
            }

            // Date separator and text if provided
            if let dateText = dateText {
                Text("•")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)

                Text(dateText)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
        }
    }

    private func avatarColor(for name: String) -> Color {
        let hash = abs(name.hashValue)
        let colors: [Color] = [
            Color(red: 0.15, green: 0.45, blue: 0.95),
            Color(red: 0.85, green: 0.25, blue: 0.35),
            Color(red: 0.15, green: 0.70, blue: 0.45),
            Color(red: 0.90, green: 0.55, blue: 0.15),
            Color(red: 0.55, green: 0.30, blue: 0.85),
            Color(red: 0.20, green: 0.65, blue: 0.85)
        ]
        return colors[hash % colors.count]
    }
}
