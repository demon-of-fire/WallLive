import AppKit
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    let appState = AppState()
    private var wallpaperManager: WallpaperManager?
    private var systemMonitor: SystemMonitor?
    private var applyObserver: Any?
    private var stopObserver: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        systemMonitor = SystemMonitor(appState: appState)
        wallpaperManager = WallpaperManager(appState: appState)
        systemMonitor?.startMonitoring()

        applyObserver = NotificationCenter.default.addObserver(
            forName: .applyWallpaper, object: nil, queue: .main
        ) { [weak self] note in
            guard let config = note.object as? WallpaperConfig else { return }
            self?.appState.addToLibrary(config)
            self?.wallpaperManager?.apply(config)
        }

        stopObserver = NotificationCenter.default.addObserver(
            forName: .stopWallpaper, object: nil, queue: .main
        ) { [weak self] _ in
            self?.wallpaperManager?.teardown()
        }

        if let config = appState.loadLastWallpaper() {
            wallpaperManager?.apply(config)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        wallpaperManager?.teardown()
        systemMonitor?.stopMonitoring()
    }
}
