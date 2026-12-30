import AppKit
import AVFoundation
import Combine

final class VideoRendererView: NSView, Pausable, Teardownable {
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var loopObserver: Any?
    private var cancellables = Set<AnyCancellable>()

    init(filePath: String, volume: Float, appState: AppState) {
        super.init(frame: .zero)
        wantsLayer = true

        let url = URL(fileURLWithPath: filePath)
        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)

        let player = AVPlayer(playerItem: item)
        player.volume = volume
        player.isMuted = volume == 0
        self.player = player

        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        layer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        self.layer?.addSublayer(layer)
        self.playerLayer = layer

        loopObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak player] _ in
            player?.seek(to: .zero)
            player?.play()
        }

        appState.$volume
            .receive(on: DispatchQueue.main)
            .sink { [weak player] vol in
                player?.volume = vol
                player?.isMuted = vol == 0
            }
            .store(in: &cancellables)

        player.play()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        playerLayer?.frame = bounds
    }

    func pause() {
        player?.pause()
    }

    func resume() {
        player?.play()
    }

    func teardown() {
        player?.pause()
        if let observer = loopObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        player = nil
    }
}
