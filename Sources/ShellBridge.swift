import Foundation
import WebKit

/// Ponte `window.webkit.messageHandlers.musix` para a aba "iPhone app" das configurações do cliente web.
/// Cada chamada devolve uma promessa com JSON em texto (mesmos formatos da ponte do Android).
/// O WebView só abre o servidor configurado (links externos vão para o Safari).
final class ShellBridge: NSObject, WKScriptMessageHandlerWithReply {
    private let onSaved: () -> Void

    init(onSaved: @escaping () -> Void) {
        self.onSaved = onSaved
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard let body = message.body as? [String: Any], let method = body["method"] as? String else {
            return replyHandler(nil, "invalid_request")
        }
        let arg = body["arg"] as? String
        switch method {
        case "getSettings":
            replyHandler(Self.json(["version": AppInfo.version, "localUrl": Settings.localUrl, "vpnUrl": Settings.vpnUrl]), nil)
        case "saveSettings":
            replyHandler(Self.json(save(arg)), nil)
        case "test":
            Task {
                async let local = Self.status(Settings.localUrl)
                async let vpn = Self.status(Settings.vpnUrl)
                let reply = Self.json(["local": await local, "vpn": await vpn])
                await MainActor.run { replyHandler(reply, nil) }
            }
        default:
            replyHandler(nil, "unknown_method")
        }
    }

    private func save(_ arg: String?) -> [String: Any] {
        guard let data = arg?.data(using: .utf8),
              let input = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return ["ok": false, "error": "invalid_request"] }
        let localText = (input["localUrl"] as? String) ?? ""
        let vpnText = ((input["vpnUrl"] as? String) ?? "").trimmingCharacters(in: .whitespaces)
        guard let local = ConnectionRules.normalizeUrl(localText) else {
            let blank = localText.trimmingCharacters(in: .whitespaces).isEmpty
            return ["ok": false, "error": blank ? "local_required" : "invalid_local"]
        }
        let vpn = ConnectionRules.normalizeUrl(vpnText)
        if vpn == nil && !vpnText.isEmpty { return ["ok": false, "error": "invalid_vpn"] }
        Settings.localUrl = local
        Settings.vpnUrl = vpn ?? ""
        DispatchQueue.main.async(execute: onSaved)
        return ["ok": true]
    }

    private static func status(_ url: String) async -> String {
        if url.isEmpty { return "unset" }
        return await Reachability.isReachable(url) ? "ok" : "down"
    }

    private static func json(_ object: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: object) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }
}
