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

    private var offlineOverlay: some View {
        VStack(spacing: 14) {
            Text(Settings.localUrl.isEmpty ? "Configure o endereço do servidor" : "Procurando o servidor…")
                .foregroundColor(.white.opacity(0.7))
            Button("Tentar de novo") { connection.recheck() }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundColor(.black)
            Button("Ajustes") { showSettings = true }
                .buttonStyle(.bordered)
                .tint(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background)
    }
}
