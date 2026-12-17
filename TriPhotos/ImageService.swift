import Photos
import UIKit

final class ImageService {
    static let shared = ImageService()
    let manager = PHCachingImageManager()
    let options: PHImageRequestOptions = {
        let o = PHImageRequestOptions()
        o.deliveryMode = .opportunistic
        o.isNetworkAccessAllowed = true
        return o
    }()

    var screenSize: CGSize {
        let b = UIScreen.main.bounds.size
        let s = UIScreen.main.scale
        return CGSize(width: b.width * s, height: b.height * s)
    }

    private var cached: [PHAsset] = []

    func prefetch(_ assets: [PHAsset]) {
        let ids = Set(assets.map(\.localIdentifier))
        let old = cached.filter { !ids.contains($0.localIdentifier) }
        if !old.isEmpty {
            manager.stopCachingImages(for: old, targetSize: screenSize, contentMode: .aspectFit, options: options)
        }
        cached = assets
        manager.startCachingImages(for: assets, targetSize: screenSize,
                                   contentMode: .aspectFit, options: options)
    }
}

/// Charge une image. Le rappel de PhotoKit est appelé plusieurs fois
/// (image floue puis nette) : on met simplement à jour l'état à chaque appel.
final class AssetImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var isFinal = false
    @Published var inCloud = false
    @Published var failed = false
    private var requestID: PHImageRequestID?

    func load(_ asset: PHAsset, thumbnail: Bool = false) {
        guard requestID == nil else { return }
        let svc = ImageService.shared
        let size = thumbnail ? CGSize(width: 400, height: 400) : svc.screenSize
        let mode: PHImageContentMode = thumbnail ? .aspectFill : .aspectFit
        requestID = svc.manager.requestImage(for: asset, targetSize: size, contentMode: mode,
                                             options: svc.options) { [weak self] image, info in
            let degraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
            let cancelled = (info?[PHImageCancelledKey] as? Bool) ?? false
            let cloud = (info?[PHImageResultIsInCloudKey] as? Bool) ?? false
            DispatchQueue.main.async {
                guard let self = self, !cancelled else { return }
                if let image = image { self.image = image }
                self.inCloud = cloud && image == nil
                self.isFinal = !degraded
                self.failed = !degraded && image == nil
            }
        }
    }

    func cancel() {
        if let id = requestID {
            ImageService.shared.manager.cancelImageRequest(id)
            requestID = nil
        }
    }
}
