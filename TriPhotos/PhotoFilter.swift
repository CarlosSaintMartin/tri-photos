import Photos
import Foundation

enum PhotoFilter: Equatable {
    case all, screenshots, videos
    case month(year: Int, month: Int)

    var storageKey: String {
        switch self {
        case .all: return "all"
        case .screenshots: return "screenshots"
        case .videos: return "videos"
        case .month(let y, let m): return String(format: "month:%04d-%02d", y, m)
        }
    }

    init(storageKey: String) {
        switch storageKey {
        case "screenshots": self = .screenshots
        case "videos": self = .videos
        default:
            if storageKey.hasPrefix("month:") {
                let parts = storageKey.dropFirst(6).split(separator: "-")
                if parts.count == 2, let y = Int(parts[0]), let m = Int(parts[1]) {
                    self = .month(year: y, month: m)
                    return
                }
            }
            self = .all
        }
    }

    private static let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "LLLL yyyy"
        return f
    }()

    var title: String {
        switch self {
        case .all: return "Toutes"
        case .screenshots: return "Captures d'écran"
        case .videos: return "Vidéos"
        case .month(let y, let m):
            var c = DateComponents()
            c.year = y; c.month = m; c.day = 1
            if let d = Calendar.current.date(from: c) {
                return PhotoFilter.monthFormatter.string(from: d).capitalized
            }
            return "\(m)/\(y)"
        }
    }

    func fetchOptions() -> PHFetchOptions {
        let o = PHFetchOptions()
        switch self {
        case .all:
            break
        case .screenshots:
            o.predicate = NSPredicate(format: "(mediaSubtypes & %d) != 0",
                                      Int(PHAssetMediaSubtype.photoScreenshot.rawValue))
        case .videos:
            o.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.video.rawValue)
        case .month(let y, let m):
            var c = DateComponents()
            c.year = y; c.month = m; c.day = 1
            let cal = Calendar.current
            if let start = cal.date(from: c), let end = cal.date(byAdding: .month, value: 1, to: start) {
                o.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@",
                                          start as NSDate, end as NSDate)
            }
        }
        return o
    }
}
