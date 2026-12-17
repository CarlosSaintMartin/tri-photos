import SwiftUI
import Photos

struct BasketView: View {
    @EnvironmentObject var model: TriModel
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 3), count: 3)

    var body: some View {
        NavigationStack {
            Group {
                if model.basket.isEmpty {
                    Text("Le panier est vide.\nGlissez une photo vers la gauche pour l'y mettre.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        Text("Touchez une photo pour la retirer du panier.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                        LazyVGrid(columns: columns, spacing: 3) {
                            ForEach(model.basket, id: \.localIdentifier) { asset in
                                BasketThumb(asset: asset)
                                    .onTapGesture { model.removeFromBasket(asset) }
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Panier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Fermer") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                if !model.basket.isEmpty { deleteBar }
            }
        }
    }

    private var deleteBar: some View {
        VStack(spacing: 6) {
            Button(role: .destructive) {
                Task { await model.deleteBasket() }
            } label: {
                Text(deleteTitle).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(model.isDeleting)
            Text("Si Photos iCloud est activé, elles seront supprimées partout.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(.bar)
    }

    private var deleteTitle: String {
        let n = model.basket.count
        var t = "Supprimer \(n) " + (n > 1 ? "photos" : "photo")
        if model.basketBytes > 0 { t += " (≈ \(AssetSize.format(model.basketBytes)))" }
        return t
    }
}

struct BasketThumb: View {
    let asset: PHAsset
    @StateObject private var loader = AssetImageLoader()

    var body: some View {
        Color.gray.opacity(0.25)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let img = loader.image {
                    Image(uiImage: img).resizable().scaledToFill()
                }
            }
            .overlay(alignment: .bottomLeading) {
                if asset.mediaType == .video {
                    Image(systemName: "video.fill").font(.caption).padding(4)
                }
            }
            .clipped()
            .contentShape(Rectangle())
            .onAppear { loader.load(asset, thumbnail: true) }
            .onDisappear { loader.cancel() }
    }
}
