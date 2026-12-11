import AVFoundation
import SwiftUI

@main
struct MusixApp: App {
    @StateObject private var connection = ConnectionManager()

    init() {
        // Som com a tela bloqueada e em segundo plano (Background Modes: audio).
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(connection)
                .preferredColorScheme(.dark)
        }
    }
}
