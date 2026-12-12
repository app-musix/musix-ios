import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var connection: ConnectionManager
    @State private var showSettings = false

    private let background = Color(red: 0.067, green: 0.067, blue: 0.067)

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            WebView(
                url: connection.serverURL,
                onLoadFailure: { connection.reportLoadFailure() },
                onOpenSettings: { showSettings = true },
                onSettingsSaved: { connection.recheck() }
            )
            if connection.serverURL == nil {
                offlineOverlay
            }
        }
        .onAppear {
            connection.start()
            if Settings.localUrl.isEmpty { showSettings = true }
        }
        .sheet(isPresented: $showSettings, onDismiss: { connection.recheck() }) {
            SettingsView()
        }
    }

    /// Tela "sem servidor" no estilo MUSIX, com o mini-jogo (ver OfflineView).
    private var offlineOverlay: some View {
        OfflineView(
            needsAddress: Settings.localUrl.isEmpty,
            onRetry: { connection.recheck() },
            onSettings: { showSettings = true }
        )
        .ignoresSafeArea()
    }
}
