import Foundation
import Network

/// Escolhe sozinho entre o endereço de casa e o da VPN: testa os dois a cada mudança de rede e,
/// sem resposta, tenta de novo com intervalos crescentes (a VPN do Tailscale leva alguns segundos).
@MainActor
final class ConnectionManager: ObservableObject {
    /// Endereço escolhido; nil enquanto nenhum responde.
    @Published private(set) var serverURL: String?

    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "musix.path")
    private var task: Task<Void, Never>?
    private var attempt = 0
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        monitor.pathUpdateHandler = { [weak self] _ in
            Task { @MainActor in self?.recheck(delay: 1) }
        }
        monitor.start(queue: monitorQueue)
        recheck()
    }

    func recheck(delay: Double = 0) {
        task?.cancel()
        task = Task { [weak self] in
            if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
            if Task.isCancelled { return }
            await self?.evaluate()
        }
    }

    /// A página não carregou: cobre a tela e procura de novo.
    func reportLoadFailure() {
        serverURL = nil
        recheck(delay: 2)
    }

    private func evaluate() async {
        let local = Settings.localUrl
        let vpn = Settings.vpnUrl
        async let localReachable = Reachability.isReachable(local)
        async let vpnReachable = Reachability.isReachable(vpn)
        let (lr, vr) = await (localReachable, vpnReachable)
        if Task.isCancelled { return }
        switch ConnectionRules.decide(localReachable: lr, vpnReachable: vr) {
        case .local:
            attempt = 0
            serverURL = local
        case .vpn:
            attempt = 0
            serverURL = vpn
        case nil:
            // Com a página já aberta não a cobrimos: a música pode seguir pelo buffer.
            let delay = ConnectionRules.retryDelaySeconds(attempt)
            attempt += 1
            recheck(delay: delay)
        }
    }
}
