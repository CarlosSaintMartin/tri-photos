import SwiftUI
import Photos

struct TriView: View {
    @EnvironmentObject var model: TriModel
    @GestureState private var dragX: CGFloat = 0
    @State private var flyX: CGFloat = 0
    @State private var crossed = false
    @State private var busy = false
    @State private var showFilters = false
    @State private var showBasket = false
    @State private var shareFile: ShareFile?
    @State private var preparingShare = false

    private let threshold: CGFloat = 0.35

    var body: some View {
        VStack(spacing: 0) {
            topBar
            GeometryReader { geo in
                content(width: geo.size.width)
                    .frame(width: geo.size.width, height: geo.size.height)
            }
            bottomBar
        }
        .background(Color.black)
        .onChange(of: dragX) { _, v in if v == 0 { crossed = false } }
        .sheet(isPresented: $showFilters) { FilterSheet() }
        .sheet(isPresented: $showBasket) { BasketView() }
        .sheet(item: $shareFile) { file in ShareSheet(items: [file.url]) }
        .alert("Attention", isPresented: Binding(
            get: { model.message != nil },
            set: { if !$0 { model.message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.message ?? "")
        }
    }

    // MARK: Barres

    private var topBar: some View {
        VStack(spacing: 6) {
            HStack {
                Button { showFilters = true } label: {
                    Label(model.filter.title, systemImage: "line.3.horizontal.decrease.circle")
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.white.opacity(0.15), in: Capsule())
                }
                .disabled(busy)
                Spacer()
            }
            if model.authStatus == .limited {
                HStack {
                    Text("Accès limité : seules les photos choisies sont triées.")
                        .font(.footnote)
                    Spacer()
                    Button("Réglages") { AuthView.openSettings() }
                        .font(.footnote.bold())
                }
                .foregroundStyle(.orange)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var bottomBar: some View {
        HStack {
            Button { model.undo() } label: {
                Image(systemName: "arrow.uturn.backward").font(.title2).frame(width: 60, height: 50)
            }
            .disabled(!model.canUndo || busy)
            .accessibilityLabel("Annuler le dernier geste")
            Spacer()
            Button { share() } label: {
                Group {
                    if preparingShare { ProgressView().tint(.white) }
                    else { Image(systemName: "square.and.arrow.up").font(.title2) }
                }
                .frame(width: 60, height: 50)
            }
            .disabled(model.current == nil || preparingShare || busy)
            .accessibilityLabel("Partager")
            Spacer()
            Button { showBasket = true } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "trash").font(.title2).frame(width: 60, height: 50)
                    if !model.basket.isEmpty {
                        Text("\(model.basket.count)")
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red, in: Capsule())
                            .offset(x: -2, y: 2)
                    }
                }
            }
            .disabled(busy)
            .accessibilityLabel("Panier")
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 24)
        .padding(.bottom, 6)
    }

    // MARK: Contenu

    @ViewBuilder
    private func content(width: CGFloat) -> some View {
        switch model.phase {
        case .loading:
            ProgressView().tint(.white)
        case .empty:
            messageView(title: "Rien à trier ici",
                        text: "Aucune photo ou vidéo ne correspond à ce filtre.")
        case .allSorted:
            messageView(title: "Tout est trié",
                        text: "Il ne reste rien à trier avec ce filtre. Les photos gardées sont dans l'album « \(albumTitle) ».")
        case .ready:
            if let asset = model.current {
                card(asset, width: width)
            }
        }
    }

    private func messageView(title: String, text: String) -> some View {
        VStack(spacing: 14) {
            Text(title).font(.title2.bold())
            Text(text).multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button("Changer de filtre") { showFilters = true }
                .buttonStyle(.borderedProminent)
            if !model.basket.isEmpty {
                Button("Ouvrir le panier") { showBasket = true }
            }
        }
        .padding(32)
    }

    private func card(_ asset: PHAsset, width: CGFloat) -> some View {
        let offsetX = dragX + flyX
        let progress = min(abs(offsetX) / (width * threshold), 1)
        let keep = offsetX > 0
        return PhotoCard(asset: asset)
            .id(asset.localIdentifier)
            .overlay {
                ZStack {
                    (keep ? Color.green : Color.red).opacity(0.45 * progress)
                    Text(keep ? "Garder" : "Supprimer")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .opacity(progress)
                }
                .allowsHitTesting(false)
            }
            .offset(x: offsetX)
            .rotationEffect(.degrees(Double(offsetX / width) * 6))
            .gesture(
                DragGesture(minimumDistance: 12)
                    .updating($dragX) { v, state, _ in
                        if !busy { state = v.translation.width }
                    }
                    .onChanged { v in
                        guard !busy else { return }
                        let over = abs(v.translation.width) >= width * threshold
                        if over && !crossed {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        }
                        crossed = over
                    }
                    .onEnded { v in
                        guard !busy else { return }
                        let tx = v.translation.width
                        crossed = false
                        flyX = tx
                        if abs(tx) >= width * threshold {
                            fly(asset, direction: tx > 0 ? 1 : -1, width: width)
                        } else {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { flyX = 0 }
                        }
                    }
            )
    }

    private func fly(_ asset: PHAsset, direction dir: CGFloat, width: CGFloat) {
        busy = true
        withAnimation(.easeIn(duration: 0.18)) { flyX = dir * width * 1.3 }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 190_000_000)
            model.swipe(dir > 0 ? .keep : .trash, asset)
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { flyX = 0 }
            busy = false
        }
    }

    private func share() {
        guard let asset = model.current else { return }
        preparingShare = true
        Task { @MainActor in
            do {
                let url = try await ShareHelper.prepare(asset)
                shareFile = ShareFile(url: url)
            } catch {
                model.message = "Impossible de préparer le partage (photo iCloud non disponible ?)."
            }
            preparingShare = false
        }
    }
}
