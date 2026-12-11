import Foundation

/// Preferências do app. Os endereços do servidor existem só aqui, no aparelho.
enum Settings {
    private static let defaults = UserDefaults.standard

    static var localUrl: String {
        get { defaults.string(forKey: "localUrl") ?? "" }
        set { defaults.set(newValue, forKey: "localUrl") }
    }

    static var vpnUrl: String {
        get { defaults.string(forKey: "vpnUrl") ?? "" }
        set { defaults.set(newValue, forKey: "vpnUrl") }
    }
}
