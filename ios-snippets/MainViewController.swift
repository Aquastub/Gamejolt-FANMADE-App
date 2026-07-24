import UIKit
import WebKit
import Capacitor

// In Xcode: open ios/App/App/Base.lproj/Main.storyboard, select the
// Bridge View Controller, and in the Identity Inspector change its
// "Custom Class" from CAPBridgeViewController to MainViewController
// (this file). That's the officially supported hook for customizing the
// WKWebViewConfiguration before Capacitor creates the WebView.
class MainViewController: CAPBridgeViewController {

    override open func webView(with frame: CGRect, configuration: WKWebViewConfiguration) -> WKWebView {
        if let jsURL = Bundle.main.url(forResource: "injected", withExtension: "js", subdirectory: "public"),
           let source = try? String(contentsOf: jsURL, encoding: .utf8) {

            // .atDocumentEnd re-runs on every navigation (including the live
            // site's own client-side route changes), and the script itself
            // uses a MutationObserver to keep re-checking as GameJolt's SPA
            // mounts/unmounts content underneath it.
            let script = WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
            configuration.userContentController.addUserScript(script)
        }

        return super.webView(with: frame, configuration: configuration)
    }
}
