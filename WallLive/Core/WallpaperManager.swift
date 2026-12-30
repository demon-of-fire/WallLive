import AppKit
import Combine

final class WallpaperManager {
    private let appState: AppState
    private var windows: [NSScreen: WallpaperWindow] = [:]
    private var renderers: [NSScreen: AnyObject] = [:]
    private var cancellables = Set<AnyCancellable>()
    private var screenObserver: Any?

    init(appState: AppState) {
        self.appState = appState

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenChange()
        }

        appState.$isPausedBySystem
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] paused in
                if paused {
                    self?.pauseAll()
                } else {
                    self?.resumeAll()
                }
            }
            .store(in: &cancellables)

        Publishers.CombineLatest(appState.$isOnBattery, appState.$isFullscreenAppActive)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] onBattery, fullscreen in
                guard let self else { return }
                let shouldPause = (appState.pauseOnBattery && onBattery)
                    || (appState.pauseOnFullscreen && fullscreen)
                appState.isPausedBySystem = shouldPause
            }
            .store(in: &cancellables)

        appState.$targetFPS
            .combineLatest(appState.$batteryFPS, appState.$isOnBattery)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _, _ in
                self?.updateFPS()
            }
            .store(in: &cancellables)
    }

    func apply(_ config: WallpaperConfig) {
        teardown()
        appState.currentWallpaper = config
        appState.saveLastWallpaper(config)
        appState.isActive = true

        for screen in NSScreen.screens {
            let window = WallpaperWindow(screen: screen)
            windows[screen] = window

            let renderer = createRenderer(for: config, in: window, on: screen)
            renderers[screen] = renderer

            window.orderBack(nil)
        }
    }

    func teardown() {
        for (_, renderer) in renderers {
            (renderer as? Pausable)?.pause()
            (renderer as? Teardownable)?.teardown()
        }
        renderers.removeAll()

        for (_, window) in windows {
            window.orderOut(nil)
        }
        windows.removeAll()

        appState.isActive = false
        appState.currentWallpaper = nil
    }

    private func createRenderer(for config: WallpaperConfig, in window: WallpaperWindow, on screen: NSScreen) -> AnyObject {
        switch config.kind {
        case .video:
            let view = VideoRendererView(
                filePath: config.source,
                volume: appState.volume,
                appState: appState
            )
            window.contentView = view
            return view

        case .shader:
            let view = ShaderRendererView(
                shaderKey: config.source,
                fps: appState.effectiveFPS
            )
            window.contentView = view
            return view

        case .web:
            let view = WebRendererView(urlString: config.source)
            window.contentView = view
            window.setInteractive(true)
            return view
        }
    }

    private func pauseAll() {
        for renderer in renderers.values {
            (renderer as? Pausable)?.pause()
        }
    }

    private func resumeAll() {
        for renderer in renderers.values {
            (renderer as? Pausable)?.resume()
        }
    }

    private func updateFPS() {
        let fps = appState.effectiveFPS
        for renderer in renderers.values {
            (renderer as? FPSAdjustable)?.setFPS(fps)
        }
    }

    private func handleScreenChange() {
        guard let config = appState.currentWallpaper else { return }
        apply(config)
    }
}

protocol Pausable: AnyObject {
    func pause()
    func resume()
}

protocol Teardownable: AnyObject {
    func teardown()
}

protocol FPSAdjustable: AnyObject {
    func setFPS(_ fps: Int)
}
