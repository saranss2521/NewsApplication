import SwiftUI
import UIKit

/// Utility helper for determining device traits, orientation, and responsive grid layouts.
public enum DeviceLayout {

    /// True if the current device is an iPad
    public static var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    /// True if the current device is an iPhone
    public static var isPhone: Bool {
        UIDevice.current.userInterfaceIdiom == .phone
    }

    /// Calculates the optimal number of grid columns based on available container width
    public static func gridColumnCount(for width: CGFloat) -> Int {
        if width >= 1000 {
            return 3
        } else if width >= 560 {
            return 2
        } else {
            return 1
        }
    }

    /// Returns GridItem columns configured for the given width
    public static func adaptiveColumns(for width: CGFloat, spacing: CGFloat = 16) -> [GridItem] {
        let count = gridColumnCount(for: width)
        return Array(repeating: GridItem(.flexible(), spacing: spacing), count: count)
    }
}
