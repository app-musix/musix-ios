import SwiftUI
import WebKit

/// Tela "sem servidor" no estilo MUSIX, com o mini-jogo: página local `offline.html`, igual à do desktop e do
/// Android. Os botões da página chamam `musix://retry` e `musix://settings`.
struct OfflineView: UIViewRepresentable {
    let needsAddress: Bool
    let onRetry: () -> Void
    let onSettings: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        web.navigationDelegate = context.coordinator
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.067, green: 0.067, blue: 0.067, alpha: 1)
        web.scrollView.backgroundColor = web.backgroundColor
        web.scrollView.isScrollEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never // a página cuida das bordas (safe-area)
        if let page = Bundle.main.url(forResource: "offline", withExtension: "html") {
            web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.applyTexts(in: web)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: OfflineView

        init(parent: OfflineView) { self.parent = parent }

        func applyTexts(in web: WKWebView) {
            guard parent.needsAddress else { return }
            web.evaluateJavaScript(
                "window.musixOffline&&(musixOffline.setTitle('Configure o endereço do servidor'),musixOffline.setStatus('Toque em Ajustes para digitar o endereço.'))"
            )
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            applyTexts(in: webView)
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, url.scheme == "musix" else {
                return decisionHandler(action.request.url?.isFileURL == true ? .allow : .cancel)
            }
            switch url.host {
            case "retry": parent.onRetry()
            case "settings": parent.onSettings()
            default: break
            }
            decisionHandler(.cancel)
        }
    }
}
