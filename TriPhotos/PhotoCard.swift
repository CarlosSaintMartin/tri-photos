import SwiftUI
import Photos
import AVKit

struct PhotoCard: View {
    let asset: PHAsset
    @StateObject private var loader = AssetImageLoader()
    @State private var playing = false

    var body: some View {
        ZStack {
            Color.black
            if let img = loader.image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            if playing {
                VideoPlayerView(asset: asset, playing: $playing)
            }
            if !loader.isFinal && !loader.failed {
                VStack(spacing: 8) {
                    ProgressView().controlSize(.large).tint(.white)
                    if loader.inCloud {
                        Text("Téléchargement depuis iCloud…")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            if loader.failed {
                Text("Photo indisponible (iCloud ?)")
                    .foregroundStyle(.secondary)
            }
            if asset.mediaType == .video && !playing {
                VStack {
                    Spacer()
                    HStack {
                        Label(Self.duration(asset.duration), systemImage: "play.fill")
                            .font(.footnote.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.black.opacity(0.6), in: Capsule())
                        Spacer()
                    }
                    .padding(12)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if asset.mediaType == .video { playing.toggle() }
        }
        .onAppear { loader.load(asset) }
        .onDisappear { loader.cancel() }
    }

    static func duration(_ t: TimeInterval) -> String {
        let s = Int(t.rounded())
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

struct VideoPlayerView: View {
    let asset: PHAsset
    @Binding var playing: Bool
    @State private var player: AVPlayer?

    var body: some View {
        Group {
            if let player = player {
                VideoPlayer(player: player).allowsHitTesting(false)
            } else {
                ProgressView().tint(.white)
            }
        }
        .onAppear {
            let o = PHVideoRequestOptions()
            o.isNetworkAccessAllowed = true
            PHImageManager.default().requestPlayerItem(forVideo: asset, options: o) { item, _ in
                DispatchQueue.main.async {
                    guard let item = item else { playing = false; return }
                    let p = AVPlayer(playerItem: item)
                    p.isMuted = true
                    player = p
                    p.play()
                }
            }
        }
        .onDisappear { player?.pause() }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { _ in
            playing = false
        }
    }
}
