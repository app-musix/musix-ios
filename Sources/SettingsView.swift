import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var local = Settings.localUrl
    @State private var vpn = Settings.vpnUrl
    @State private var error: String?
    @State private var result: String?
    @State private var testing = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Endereços do servidor"),
                        footer: Text("Ficam só neste aparelho. O endereço de casa é o da rede local; o da VPN é o do Tailscale. Com o VPN On Demand do Tailscale ligado, o app usa o que responde.")) {
                    TextField("Casa (ex.: 192.168.0.10:1972)", text: $local)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                    TextField("VPN / Tailscale (opcional)", text: $vpn)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                }
                if let error {
                    Section { Text(error).foregroundColor(.red) }
                }
                Section {
                    Button("Salvar") { if save() { dismiss() } }
                    Button(testing ? "Testando…" : "Testar agora") { test() }
                        .disabled(testing)
                    if let result { Text(result).font(.footnote).foregroundColor(.secondary) }
                }
                Section(footer: Text("MUSIX iOS \(AppInfo.version)")) { EmptyView() }
            }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }

    private func save() -> Bool {
        guard let home = ConnectionRules.normalizeUrl(local) else {
            error = local.trimmingCharacters(in: .whitespaces).isEmpty ? "Informe o endereço de casa." : "Endereço de casa inválido."
            return false
        }
        let vpnText = vpn.trimmingCharacters(in: .whitespaces)
        let vpnUrl = ConnectionRules.normalizeUrl(vpnText)
        if vpnUrl == nil && !vpnText.isEmpty {
            error = "Endereço da VPN inválido."
            return false
        }
        error = nil
        Settings.localUrl = home
        Settings.vpnUrl = vpnUrl ?? ""
        local = home
        vpn = vpnUrl ?? ""
        return true
    }

    private func test() {
        guard save() else { return }
        testing = true
        result = nil
        Task {
            async let l = describe(Settings.localUrl)
            async let v = describe(Settings.vpnUrl)
            let text = "Casa: \(await l)\nVPN: \(await v)"
            result = text
            testing = false
        }
    }

    private func describe(_ url: String) async -> String {
        if url.isEmpty { return "não configurado" }
        return await Reachability.isReachable(url) ? "responde" : "sem resposta"
    }
}
