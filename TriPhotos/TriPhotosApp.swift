import SwiftUI
import AVFoundation

@main
struct TriPhotosApp: App {
    @StateObject private var model = TriModel()

    init() {
        // Lecture vidéo muette qui ne coupe pas la musique en cours.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .preferredColorScheme(.dark)
        }
    }
}
