import Photos
import Foundation

enum AssetSize {
    /// Taille approximative en octets, via la clé non documentée « fileSize ».
    /// Renvoie 0 si la clé est absente (on n'affiche alors aucun chiffre).
    static func bytes(of asset: PHAsset) -> Int64 {
        var total: Int64 = 0
        for resource in PHAssetResource.assetResources(for: asset) {
            if resource.responds(to: NSSelectorFromString("fileSize")),
               let n = resource.value(forKey: "fileSize") as? NSNumber {
                total += n.int64Value
            }
        }
        return total
    }

    static func format(_ bytes: Int64) -> String {
        let f = ByteCountFormatter()
        f.allowedUnits = [.useMB, .useGB]
        f.countStyle = .file
        f.locale = Locale(identifier: "fr_FR")
        return f.string(fromByteCount: bytes)
    }
}
