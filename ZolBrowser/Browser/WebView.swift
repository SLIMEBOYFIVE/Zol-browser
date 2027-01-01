import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let tabID: UUID
    @Binding var url: URL?
    @Binding var title: String
    @Binding var isLoading: Bool
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var estimatedProgress: Double

    var onNavigate: ((URL) -> Void)?
    var ruffleEnabled: Bool
    var desktopMode: Bool
    var customUserAgent: String
    var blockAds: Bool

    weak var coordinatorRef: Coordinator?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.javaScriptCanOpenWindowsAutomatically = true

        let userContent = config.userContentController

        if let inputJS = loadJS(named: "InputInjector") {
            let script = WKUserScript(source: inputJS, injectionTime: .atDocumentStart, forMainFrameOnly: false)
            userContent.addUserScript(script)
        }

        if ruffleEnabled, let ruffleJS = loadJS(named: "RuffleInjector") {
            let script = WKUserScript(source: ruffleJS, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
            userContent.addUserScript(script)
        }

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground

        if !customUserAgent.isEmpty {
            webView.customUserAgent = customUserAgent
        } else if desktopMode {
            webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        }

        context.coordinator.webView = webView
        context.coordinator.parent = self
        context.coordinator.observe(webView)

        if let url = url {
            webView.load(URLRequest(url: url))
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.parent = self

        if let newURL = url,
           webView.url?.absoluteString != newURL.absoluteString,
           context.coordinator.lastRequestedURL != newURL {
            context.coordinator.lastRequestedURL = newURL
            webView.load(URLRequest(url: newURL))
        }
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        coordinator.teardown()
    }

    private func loadJS(named name: String) -> String? {
        if let url = Bundle.main.url(forResource: name, withExtension: "js"),
           let source = try? String(contentsOf: url, encoding: .utf8) {
            return source
        }
        return nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: WebView
        weak var webView: WKWebView?
        var lastRequestedURL: URL?
        private var observations: [NSKeyValueObservation] = []

        init(_ parent: WebView) {
            self.parent = parent
        }

        func observe(_ webView: WKWebView) {
            observations = [
                webView.observe(\.estimatedProgress) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        self?.parent.estimatedProgress = wv.estimatedProgress
                    }
                },
                webView.observe(\.title) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        self?.parent.title = wv.title ?? ""
                    }
                },
                webView.observe(\.canGoBack) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        self?.parent.canGoBack = wv.canGoBack
                    }
                },
                webView.observe(\.canGoForward) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        self?.parent.canGoForward = wv.canGoForward
                    }
                },
                webView.observe(\.isLoading) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        self?.parent.isLoading = wv.isLoading
                    }
                },
                webView.observe(\.url) { [weak self] wv, _ in
                    DispatchQueue.main.async {
                        if let url = wv.url {
                            self?.parent.url = url
                            self?.parent.onNavigate?(url)
                        }
                    }
                }
            ]
        }

        func teardown() {
            observations.forEach { $0.invalidate() }
            observations.removeAll()
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            parent.title = webView.title ?? ""
            if let url = webView.url {
                parent.url = url
                parent.onNavigate?(url)
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }

        func injectKey(key: String, code: String, keyCode: Int, down: Bool) {
            let type = down ? "keydown" : "keyup"
            let js = """
            (function() {
                const opts = {
                    key: '\(key)',
                    code: '\(code)',
                    keyCode: \(keyCode),
                    which: \(keyCode),
                    bubbles: true,
                    cancelable: true
                };
                const ev = new KeyboardEvent('\(type)', opts);
                document.dispatchEvent(ev);
                window.dispatchEvent(ev);
                if (document.activeElement) document.activeElement.dispatchEvent(ev);
            })();
            """
            webView?.evaluateJavaScript(js, completionHandler: nil)
        }

        func injectMouseMove(x: Double, y: Double) {
            let js = """
            (function() {
                const el = document.elementFromPoint(\(x), \(y)) || document.body;
                const ev = new MouseEvent('mousemove', {
                    clientX: \(x), clientY: \(y),
                    bubbles: true, cancelable: true, view: window
                });
                el.dispatchEvent(ev);
            })();
            """
            webView?.evaluateJavaScript(js, completionHandler: nil)
        }

        func injectMouseClick(x: Double, y: Double, button: Int = 0, down: Bool) {
            let type = down ? "mousedown" : "mouseup"
            let js = """
            (function() {
                const el = document.elementFromPoint(\(x), \(y)) || document.body;
                const ev = new MouseEvent('\(type)', {
                    clientX: \(x), clientY: \(y),
                    button: \(button), buttons: \(down ? 1 : 0),
                    bubbles: true, cancelable: true, view: window
                });
                el.dispatchEvent(ev);
                if (!\(down ? "true" : "false")) {
                    const click = new MouseEvent('click', {
                        clientX: \(x), clientY: \(y),
                        button: \(button),
                        bubbles: true, cancelable: true, view: window
                    });
                    el.dispatchEvent(click);
                }
            })();
            """
            webView?.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}
