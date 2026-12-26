import SwiftUI
import WebKit

struct WebViewRepresentable: UIViewRepresentable {
    @ObservedObject var viewModel: BrowserViewModel
    @ObservedObject var clickerVM: AutoClickerViewModel

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black

        viewModel.webView = webView

        // Observe loading state
        context.coordinator.observe(webView: webView)

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Inject click events when auto clicker is running
        if clickerVM.isRunning, let point = clickerVM.targetPoint {
            injectClick(webView: webView, at: point, mode: clickerVM.clickMode)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    private func injectClick(webView: WKWebView, at point: CGPoint, mode: AutoClickerViewModel.ClickMode) {
        let js: String
        switch mode {
        case .single:
            js = """
            (function() {
                var el = document.elementFromPoint(\(point.x), \(point.y));
                if (el) {
                    var evt = new MouseEvent('click', {
                        bubbles: true,
                        cancelable: true,
                        clientX: \(point.x),
                        clientY: \(point.y),
                        view: window
                    });
                    el.dispatchEvent(evt);

                    // Also dispatch pointer events for modern sites
                    var pDown = new PointerEvent('pointerdown', {
                        bubbles: true, clientX: \(point.x), clientY: \(point.y), view: window
                    });
                    var pUp = new PointerEvent('pointerup', {
                        bubbles: true, clientX: \(point.x), clientY: \(point.y), view: window
                    });
                    el.dispatchEvent(pDown);
                    el.dispatchEvent(pUp);
                }
            })();
            """
        case .double:
            js = """
            (function() {
                var el = document.elementFromPoint(\(point.x), \(point.y));
                if (el) {
                    var evt = new MouseEvent('dblclick', {
                        bubbles: true,
                        cancelable: true,
                        clientX: \(point.x),
                        clientY: \(point.y),
                        view: window
                    });
                    el.dispatchEvent(evt);
                }
            })();
            """
        case .hold:
            js = """
            (function() {
                var el = document.elementFromPoint(\(point.x), \(point.y));
                if (el) {
                    var down = new MouseEvent('mousedown', {
                        bubbles: true, cancelable: true,
                        clientX: \(point.x), clientY: \(point.y), view: window
                    });
                    el.dispatchEvent(down);
                }
            })();
            """
        }
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        let viewModel: BrowserViewModel
        private var observations: [NSKeyValueObservation] = []

        init(viewModel: BrowserViewModel) {
            self.viewModel = viewModel
        }

        func observe(webView: WKWebView) {
            observations = [
                webView.observe(\.canGoBack, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.canGoBack = wv.canGoBack }
                },
                webView.observe(\.canGoForward, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.canGoForward = wv.canGoForward }
                },
                webView.observe(\.isLoading, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.isLoading = wv.isLoading }
                },
                webView.observe(\.estimatedProgress, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.loadingProgress = wv.estimatedProgress }
                },
                webView.observe(\.url, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.currentURL = wv.url?.absoluteString }
                },
                webView.observe(\.title, options: .new) { [weak self] wv, _ in
                    DispatchQueue.main.async { self?.viewModel.pageTitle = wv.title }
                }
            ]
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            return .allow
        }
    }
}
