import Photos
import SwiftUI

struct ShareFile: Identifiable {
    let id = UUID()
    let url: URL
}

enum ShareError: Error { case noResource }

enum ShareHelper {
    /// Écrit l'original (pleine taille) dans un dossier temporaire.
    static func prepare(_ asset: PHAsset) async throws -> URL {
        let resources = PHAssetResource.assetResources(for: asset)
        let wanted: [PHAssetResourceType] = asset.mediaType == .video
            ? [.fullSizeVideo, .video] : [.fullSizePhoto, .photo]
        var chosen: PHAssetResource?
        for t in wanted {
            if let r = resources.first(where: { $0.type == t }) { chosen = r; break }
        }
        guard let res = chosen else { throw ShareError.noResource }
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("TriPhotosShare", isDirectory: true)
        try? FileManager.default.removeItem(at: dir)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent(res.originalFilename)
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
            PHAssetResourceManager.default().writeData(for: res, toFile: url, options: options) { error in
                if let error = error { c.resume(throwing: error) } else { c.resume() }
            }
        }
        return url
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        vc.completionWithItemsHandler = { _, _, _, _ in
            for case let url as URL in items { try? FileManager.default.removeItem(at: url) }
        }
        return vc
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
