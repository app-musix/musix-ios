import SwiftUI
import UIKit
import WebKit

/// O cliente web do MUSIX em tela cheia. Cada endereço é uma origem diferente para o WebKit, então o
/// login é copiado ao trocar entre casa e VPN.
struct WebView: UIViewRepresentable {
    let url: String?
    let onLoadFailure: () -> Void
    let onOpenSettings: () -> Void
    let onSettingsSaved: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLoadFailure: onLoadFailure, onOpenSettings: onOpenSettings)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.applicationNameForUserAgent = "MusixIOS/\(AppInfo.version)"
        config.userContentController.addScriptMessageHandler(
            ShellBridge(onSaved: onSettingsSaved), contentWorld: .page, name: "musix"
        )
        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = true
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.067, green: 0.067, blue: 0.067, alpha: 1)
        web.scrollView.backgroundColor = web.backgroundColor
        web.scrollView.contentInsetAdjustmentBehavior = .automatic
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onLoadFailure = onLoadFailure
        context.coordinator.onOpenSettings = onOpenSettings
        if let url { context.coordinator.show(url, in: web) }
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var onLoadFailure: () -> Void
        var onOpenSettings: () -> Void
        /// Endereço (origem) carregado; nil antes da primeira carga ou depois de uma falha.
        private var loadedBase: String?

        init(onLoadFailure: @escaping () -> Void, onOpenSettings: @escaping () -> Void) {
            self.onLoadFailure = onLoadFailure
            self.onOpenSettings = onOpenSettings
        }

        func show(_ base: String, in web: WKWebView) {
            if base == loadedBase { return }
            let current = loadedBase
            var path = ""
            if let current, let now = web.url?.absoluteString, now.hasPrefix(current) {
                path = String(now.dropFirst(current.count))
            }
            loadedBase = base
            guard let target = URL(string: base + path) else { return }
            if let current {
                copyCookies(from: current, to: base, in: web) { web.load(URLRequest(url: target)) }
            } else {
                web.load(URLRequest(url: target))
            }
        }

        private func copyCookies(from: String, to: String, in web: WKWebView, then next: @escaping () -> Void) {
            guard let fromHost = URL(string: from)?.host, let toHost = URL(string: to)?.host, fromHost != toHost else {
                next()
                return
            }
            let store = web.configuration.websiteDataStore.httpCookieStore
            store.getAllCookies { cookies in
                let mine = cookies.filter { $0.domain.trimmingCharacters(in: CharacterSet(charactersIn: ".")) == fromHost }
                let group = DispatchGroup()
                for cookie in mine {
                    var props = cookie.properties ?? [:]
                    props[.domain] = toHost
                    props[.expires] = Date().addingTimeInterval(30 * 24 * 60 * 60)
                    if let copy = HTTPCookie(properties: props) {
                        group.enter()
                        store.setCookie(copy) { group.leave() }
                    }
                }
                group.notify(queue: .main, execute: next)
            }
        }

        // Links para fora do servidor abrem no navegador; musix://settings abre os ajustes.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let target = action.request.url else { return decisionHandler(.allow) }
            if target.scheme == "musix" {
                onOpenSettings()
                return decisionHandler(.cancel)
            }
            if target.scheme == "about" || target.scheme == "blob" || target.scheme == "data" {
                return decisionHandler(.allow)
            }
            if let base = loadedBase, URL(string: base)?.host == target.host { return decisionHandler(.allow) }
            if action.navigationType == .other && action.targetFrame?.isMainFrame != true { return decisionHandler(.allow) }
            UIApplication.shared.open(target)
            decisionHandler(.cancel)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            loadedBase = nil
            onLoadFailure()
        }

        // target=_blank: abre na mesma página.
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if action.targetFrame == nil, let url = action.request.url { webView.load(URLRequest(url: url)) }
            return nil
        }
    }
}
