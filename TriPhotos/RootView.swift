import SwiftUI
import Photos

struct RootView: View {
    @EnvironmentObject var model: TriModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch model.authStatus {
            case .authorized, .limited:
                TriView()
            default:
                AuthView()
            }
        }
        .onAppear { model.refreshAuth() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.refreshAuth() }
        }
    }
}
