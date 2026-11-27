import SwiftUI
import UIKit

struct DeviceLayout {

    // MARK: - Device Type

    /// Returns true when the app is running on an iPad.
    static var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    // MARK: - Adaptive Grid Columns

    /// Returns the appropriate number of grid columns
    /// based on the available screen width.
    static func adaptiveColumns(
        for width: CGFloat
    ) -> [GridItem] {

        let columnCount: Int

        if width >= 1000 {
            // Large iPad / wide landscape
            columnCount = 3

        } else if width >= 700 {
            // iPad / landscape iPhone
            columnCount = 2

        } else if width >= 560 {
            // Wide iPhone / compact iPad layout
            columnCount = 2

        } else {
            // Portrait iPhone
            columnCount = 1
        }

        return Array(
            repeating: GridItem(
                .flexible(),
                spacing: 16
            ),
            count: columnCount
        )
    }
}
