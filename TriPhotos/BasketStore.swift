import Foundation

/// Panier persistant : liste d'identifiants dans Application Support/panier.json.
struct BasketStore {
    private var url: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("panier.json")
    }

    func load() -> [String] {
        guard let data = try? Data(contentsOf: url),
              let ids = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return ids
    }

    func save(_ ids: [String]) {
        if let data = try? JSONEncoder().encode(ids) {
            try? data.write(to: url, options: .atomic)
        }
    }
}
