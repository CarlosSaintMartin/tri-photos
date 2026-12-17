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
    private var rebuildGeneration = 0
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
        current = nil
        rebuildGeneration += 1
        let generation = rebuildGeneration
        Task {
            // Laisse finir les ajouts à l'album en cours, et l'écran afficher le chargement.
            await albumTask?.value
            await Task.yield()
            guard generation == rebuildGeneration else { return }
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

    func swipe(_ decision: Decision, _ target: PHAsset) {
        guard let asset = current, asset.localIdentifier == target.localIdentifier else { return }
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
        guard !basket.isEmpty, !isDeleting else { return }
        isDeleting = true
        defer { isDeleting = false }
        // Ne garde que les éléments qui existent encore dans la photothèque.
        let existing = Self.fetchExisting(basket.map(\.localIdentifier))
        basket.removeAll { existing[$0.localIdentifier] == nil }
        saveBasket()
        updateBytes()
        let items = basket.compactMap { existing[$0.localIdentifier] }
        guard !items.isEmpty else { return }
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
        let remaining = Self.fetchExisting(items.map(\.localIdentifier))
        basket.removeAll { remaining[$0.localIdentifier] == nil }
        saveBasket()
        updateBytes()
        loadMonths()
        rebuild()
    }

    private static func fetchExisting(_ ids: [String]) -> [String: PHAsset] {
        var found: [String: PHAsset] = [:]
        PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil).enumerateObjects { a, _, _ in
            found[a.localIdentifier] = a
        }
        return found
    }

    // MARK: Mois

    /// Mois qui contiennent des photos (les 240 plus récents).
    func loadMonths() {
        Task {
            let list = await Task.detached(priority: .utility) { () -> [PhotoFilter] in
                let o = PHFetchOptions()
                o.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
                let r = PHAsset.fetchAssets(with: o)
                let cal = Calendar.current
                var out: [PhotoFilter] = []
                var last = -1
                r.enumerateObjects { a, _, stop in
                    guard let d = a.creationDate else { return }
                    let c = cal.dateComponents([.year, .month], from: d)
                    guard let y = c.year, let m = c.month else { return }
                    let key = y * 12 + m
                    if key != last {
                        last = key
                        out.append(.month(year: y, month: m))
                        if out.count >= 240 { stop.pointee = true }
                    }
                }
                return out
            }.value
            months = list
        }
    }
}
