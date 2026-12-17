import SwiftUI
import Photos

struct AuthView: View {
    @EnvironmentObject var model: TriModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundStyle(.white)
            Text("Tri Photos")
                .font(.largeTitle.bold())
            Text(explanation)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            if model.authStatus == .notDetermined {
                Button("Autoriser l'accès aux photos") {
                    Task { await model.requestAuth() }
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button("Ouvrir les Réglages") { Self.openSettings() }
                    .buttonStyle(.borderedProminent)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }

    private var explanation: String {
        switch model.authStatus {
        case .notDetermined:
            return "Faites défiler vos photos : glissez à droite pour garder, à gauche pour mettre au panier. Rien ne quitte votre iPhone."
        default:
            return "L'accès aux photos est refusé. Dans Réglages > Tri Photos > Photos, choisissez « Toutes les photos », puis revenez ici."
        }
    }

    static func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
