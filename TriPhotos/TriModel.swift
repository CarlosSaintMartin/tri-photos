import Photos
import SwiftUI

let albumTitle = "Triées"

@MainActor
final class TriModel: ObservableObject {
    enum Phase { case loading, ready, empty, allSorted }
    enum Decision { case keep, trash }
    struct Entry { let asset: PHAsset; let decision: Decision }

    @Published var authStatus: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    @Published var phase: Phase = .loading
    @Published var current: PHAsset?
    @Published var filter: PhotoFilter
    @Published var months: [PhotoFilter] = []
    @Published var basket: [PHAsset] = []
    @Published var basketBytes: Int64 = 0
    @Published var canUndo = false
    @Published var isDeleting = false
    @Published var message: String?

    private var started = false
    private var result: PHFetchResult<PHAsset>?
    private var order: [Int] = []
    private var cursor = 0
    private var upcoming: [PHAsset] = []
    private var keptIDs = Set<String>()
    private var history: [Entry] = []
    private var sizeCache: [String: Int64] = [:]
    private var bytesGeneration = 0
    private var albumTask: Task<Void, Never>?
    private let store = BasketStore()

    init() {
        filter = PhotoFilter(storageKey: UserDefaults.standard.string(forKey: "filter") ?? "all")
    }

    // MARK: Autorisation

    func refreshAuth() {
        authStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if (authStatus == .authorized || authStatus == .limited) && !started {
            started = true
            start()
        }
    }

    func requestAuth() async {
        _ = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        refreshAuth()
    }

    private func start() {
        loadBasket()
        loadMonths()
        rebuild()
    }

    // MARK: Fil de photos

    func setFilter(_ f: PhotoFilter) {
        guard f != filter else { return }
        filter = f
        UserDefaults.standard.set(f.storageKey, forKey: "filter")
        rebuild()
    }

    func rebuild() {
        phase = .loading
        keptIDs = []
        if let album = findAlbum() {
            PHAsset.fetchAssets(in: album, options: nil).enumerateObjects { a, _, _ in
                self.keptIDs.insert(a.localIdentifier)
            }
        }
        let r = PHAsset.fetchAssets(with: filter.fetchOptions())
        result = r
        order = Array(0..<r.count).shuffled()
        cursor = 0
        upcoming = []
        history = []
        canUndo = false
        if r.count == 0 {
            current = nil
            phase = .empty
            return
        }
        advance()
    }

    private func fillUpcoming() {
        guard let r = result else { return }
        let basketIDs = Set(basket.map(\.localIdentifier))
        while upcoming.count < 3 && cursor < order.count {
            let a = r.object(at: order[cursor])
            cursor += 1
            if keptIDs.contains(a.localIdentifier) || basketIDs.contains(a.localIdentifier) { continue }
            upcoming.append(a)
        }
    }

    private func advance() {
        fillUpcoming()
        if upcoming.isEmpty {
            current = nil
            phase = .allSorted
        } else {
            current = upcoming.removeFirst()
            phase = .ready
            fillUpcoming()
        }
        ImageService.shared.prefetch(upcoming)
    }

    func swipe(_ decision: Decision) {
        guard let asset = current else { return }
        history.append(Entry(asset: asset, decision: decision))
        canUndo = true
        switch decision {
        case .keep:
            keptIDs.insert(asset.localIdentifier)
            enqueue { [weak self] in
                let ok = await Self.addToAlbum(asset)
                if !ok { self?.albumFailed(asset) }
            }
        case .trash:
            basket.append(asset)
            saveBasket()
            updateBytes()
        }
        advance()
    }

    func undo() {
        guard let entry = history.popLast() else { return }
        canUndo = !history.isEmpty
        switch entry.decision {
        case .keep:
            keptIDs.remove(entry.asset.localIdentifier)
            enqueue { await Self.removeFromAlbum(entry.asset) }
        case .trash:
            basket.removeAll { $0.localIdentifier == entry.asset.localIdentifier }
            saveBasket()
            updateBytes()
        }
        if let c = current { upcoming.insert(c, at: 0) }
        current = entry.asset
        phase = .ready
        ImageService.shared.prefetch(upcoming)
    }

    private func albumFailed(_ asset: PHAsset) {
        keptIDs.remove(asset.localIdentifier)
        message = "Impossible d'ajouter la photo à l'album « \(albumTitle) »."
    }

    // MARK: Album « Triées » (opérations en file, une à la fois)

    private func enqueue(_ op: @escaping () async -> Void) {
        let previous = albumTask
        albumTask = Task {
            await previous?.value
            await op()
        }
    }

    private func findAlbum() -> PHAssetCollection? {
        Self.fetchAlbum()
    }

    nonisolated private static func fetchAlbum() -> PHAssetCollection? {
        let o = PHFetchOptions()
        o.predicate = NSPredicate(format: "title = %@", albumTitle)
        return PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: o).firstObject
    }

    nonisolated private static func addToAlbum(_ asset: PHAsset) async -> Bool {
        do {
            if let album = fetchAlbum() {
                try await PHPhotoLibrary.shared().performChanges {
                    PHAssetCollectionChangeRequest(for: album)?.addAssets([asset] as NSArray)
                }
            } else {
                try await PHPhotoLibrary.shared().performChanges {
                    let req = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: albumTitle)
                    req.addAssets([asset] as NSArray)
                }
            }
            return true
        } catch {
            return false
        }
    }

    nonisolated private static func removeFromAlbum(_ asset: PHAsset) async {
        guard let album = fetchAlbum() else { return }
        try? await PHPhotoLibrary.shared().performChanges {
            PHAssetCollectionChangeRequest(for: album)?.removeAssets([asset] as NSArray)
        }
    }

    // MARK: Panier

    private func loadBasket() {
        let ids = store.load()
        guard !ids.isEmpty else { return }
        var byID: [String: PHAsset] = [:]
        PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil).enumerateObjects { a, _, _ in
            byID[a.localIdentifier] = a
        }
        basket = ids.compactMap { byID[$0] }
        updateBytes()
    }

    private func saveBasket() {
        store.save(basket.map(\.localIdentifier))
    }

    func removeFromBasket(_ asset: PHAsset) {
        basket.removeAll { $0.localIdentifier == asset.localIdentifier }
        history.removeAll { $0.asset.localIdentifier == asset.localIdentifier }
        canUndo = !history.isEmpty
        saveBasket()
        updateBytes()
    }

    private func updateBytes() {
        bytesGeneration += 1
        let generation = bytesGeneration
        let items = basket
        Task {
            var total: Int64 = 0
            var missing: [PHAsset] = []
            for a in items {
                if let s = sizeCache[a.localIdentifier] { total += s } else { missing.append(a) }
            }
            if !missing.isEmpty {
                let toCompute = missing
                let sizes = await Task.detached(priority: .utility) {
                    toCompute.map { AssetSize.bytes(of: $0) }
                }.value
                for (a, s) in zip(toCompute, sizes) {
                    sizeCache[a.localIdentifier] = s
                    total += s
                }
            }
            if generation == bytesGeneration { basketBytes = total }
        }
    }

    func deleteBasket() async {
        let items = basket
        guard !items.isEmpty, !isDeleting else { return }
        isDeleting = true
        defer { isDeleting = false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(items as NSArray)
            }
        } catch {
            if (error as? PHPhotosError)?.code != .userCancelled {
                message = "La suppression a échoué. Le panier est conservé."
            }
            return
        }
        var remaining = Set<String>()
        PHAsset.fetchAssets(withLocalIdentifiers: items.map(\.localIdentifier), options: nil)
            .enumerateObjects { a, _, _ in remaining.insert(a.localIdentifier) }
        basket.removeAll { !remaining.contains($0.localIdentifier) }
        saveBasket()
        updateBytes()
        loadMonths()
        rebuild()
    }

    // MARK: Mois

    func loadMonths() {
        let o = PHFetchOptions()
        o.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        o.fetchLimit = 1
        guard let oldest = PHAsset.fetchAssets(with: o).firstObject?.creationDate else {
            months = []
            return
        }
        let cal = Calendar.current
        let now = cal.dateComponents([.year, .month], from: Date())
        let old = cal.dateComponents([.year, .month], from: oldest)
        guard var y = now.year, var m = now.month, let oy = old.year, let om = old.month else { return }
        var list: [PhotoFilter] = []
        while y * 12 + m >= oy * 12 + om && list.count < 1200 {
            list.append(.month(year: y, month: m))
            m -= 1
            if m == 0 { m = 12; y -= 1 }
        }
        months = list
    }
}
