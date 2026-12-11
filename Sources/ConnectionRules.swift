import Foundation

/// Regras puras de conexão, para poderem ser testadas sem aparelho. O iOS não deixa o app ligar a VPN:
/// quem liga é o VPN On Demand do Tailscale. Aqui só escolhemos o endereço que responde.
enum ConnectionRules {
    enum Target { case local, vpn }

    static func decide(localReachable: Bool, vpnReachable: Bool) -> Target? {
        if localReachable { return .local }
        if vpnReachable { return .vpn }
        return nil
    }

    private static let retryDelays: [Double] = [1, 2, 4, 8]
    private static let steadyRetry: Double = 15

    static func retryDelaySeconds(_ attempt: Int) -> Double {
        attempt >= 0 && attempt < retryDelays.count ? retryDelays[attempt] : steadyRetry
    }

    /// Aceita "host:porta" ou uma URL completa e devolve só a origem, ou nil se não servir.
    static func normalizeUrl(_ input: String) -> String? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return nil }
        let withScheme = text.contains("://") ? text : "http://\(text)"
        guard let parts = URLComponents(string: withScheme),
              let scheme = parts.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = parts.host, !host.isEmpty
        else { return nil }
        let port = parts.port.map { ":\($0)" } ?? ""
        return "\(scheme)://\(host)\(port)"
    }
}
