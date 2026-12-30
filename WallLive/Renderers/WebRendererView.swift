import AppKit
import WebKit

final class WebRendererView: NSView, Pausable, Teardownable {
    private var webView: WKWebView!

    init(urlString: String) {
        super.init(frame: .zero)

        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        config.mediaTypesRequiringUserActionForPlayback = []
        config.suppressesIncrementalRendering = false

        webView = WKWebView(frame: .zero, configuration: config)
        webView.autoresizingMask = [.width, .height]
        webView.setValue(false, forKey: "drawsBackground")
        addSubview(webView)

        if let url = URL(string: urlString) {
            if url.isFileURL {
                webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
            } else {
                webView.load(URLRequest(url: url))
            }
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        webView.frame = bounds
    }

    func pause() {
        webView.evaluateJavaScript("document.hidden = true; window.dispatchEvent(new Event('walllive-pause'))")
    }

    func resume() {
        webView.evaluateJavaScript("document.hidden = false; window.dispatchEvent(new Event('walllive-resume'))")
    }

    func teardown() {
        webView.stopLoading()
        webView.loadHTMLString("", baseURL: nil)
    }
}
