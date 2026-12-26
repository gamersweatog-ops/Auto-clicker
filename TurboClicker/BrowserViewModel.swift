import SwiftUI
import WebKit
import Combine

class BrowserViewModel: ObservableObject {
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var loadingProgress: Double = 0
    @Published var currentURL: String?
    @Published var pageTitle: String?

    weak var webView: WKWebView?

    func loadURL(_ urlString: String) {
        var processedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)

        // If it doesn't look like a URL, treat as search
        if !processedURL.contains(".") || processedURL.contains(" ") {
            let query = processedURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? processedURL
            processedURL = "https://www.google.com/search?q=\(query)"
        } else if !processedURL.hasPrefix("http://") && !processedURL.hasPrefix("https://") {
            processedURL = "https://\(processedURL)"
        }

        guard let url = URL(string: processedURL) else { return }
        webView?.load(URLRequest(url: url))
    }

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }

    func reload() {
        webView?.reload()
    }

    func stopLoading() {
        webView?.stopLoading()
    }
}
