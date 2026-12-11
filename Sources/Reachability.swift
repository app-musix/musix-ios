import Foundation

enum Reachability {
    private static let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 3
        config.timeoutIntervalForResource = 3
        config.waitsForConnectivity = false
        return URLSession(configuration: config)
    }()

    /// VPN ativa não prova que o servidor responde por ela: só uma requisição prova.
    static func isReachable(_ url: String) async -> Bool {
        guard !url.isEmpty, let target = URL(string: url) else { return false }
        do {
            let (_, response) = try await session.data(from: target)
            guard let http = response as? HTTPURLResponse else { return false }
            return http.statusCode < 500
        } catch {
            return false
        }
    }
}
