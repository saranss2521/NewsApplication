import SwiftUI
import SafariServices

/// In-App Safari View Controller for browsing the original article website.
public struct SafariWebView: UIViewControllerRepresentable {
    let url: URL

    public init(url: URL) {
        self.url = url
    }

    public func makeUIViewController(context: Context) -> SFSafariViewController {
        let configuration = SFSafariViewController.Configuration()
        configuration.entersReaderIfAvailable = true
        let safariVC = SFSafariViewController(url: url, configuration: configuration)
        safariVC.preferredControlTintColor = UIColor(AppTheme.primaryBlue)
        return safariVC
    }

    public func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
