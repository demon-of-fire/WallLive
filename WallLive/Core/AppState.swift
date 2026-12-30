import Foundation
import Combine
import AppKit

final class AppState: ObservableObject {
    @Published var isActive = false
    @Published var isPausedBySystem = false
    @Published var currentWallpaper: WallpaperConfig?
    @Published var library: [WallpaperConfig] = []

    @Published var pauseOnBattery: Bool {
        didSet { UserDefaults.standard.set(pauseOnBattery, forKey: "pauseOnBattery") }
    }
    @Published var pauseOnFullscreen: Bool {
        didSet { UserDefaults.standard.set(pauseOnFullscreen, forKey: "pauseOnFullscreen") }
    }
    @Published var targetFPS: Int {
        didSet { UserDefaults.standard.set(targetFPS, forKey: "targetFPS") }
    }
    @Published var batteryFPS: Int {
        didSet { UserDefaults.standard.set(batteryFPS, forKey: "batteryFPS") }
    }
    @Published var volume: Float {
        didSet { UserDefaults.standard.set(volume, forKey: "volume") }
    }
    @Published var isOnBattery = false
    @Published var isFullscreenAppActive = false
    @Published var launchAtLogin: Bool {
        didSet { UserDefaults.standard.set(launchAtLogin, forKey: "launchAtLogin") }
    }

    var effectiveFPS: Int {
        isOnBattery ? batteryFPS : targetFPS
    }

    var shouldPause: Bool {
        (pauseOnBattery && isOnBattery) || (pauseOnFullscreen && isFullscreenAppActive)
    }

    private let libraryURL: URL = {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("WallLive", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("library.json")
    }()

    init() {
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            "pauseOnBattery": true,
            "pauseOnFullscreen": true,
            "targetFPS": 30,
            "batteryFPS": 15,
            "volume": 0.0,
            "launchAtLogin": false
        ])
        self.pauseOnBattery = defaults.bool(forKey: "pauseOnBattery")
        self.pauseOnFullscreen = defaults.bool(forKey: "pauseOnFullscreen")
        self.targetFPS = defaults.integer(forKey: "targetFPS")
        self.batteryFPS = defaults.integer(forKey: "batteryFPS")
        self.volume = defaults.float(forKey: "volume")
        self.launchAtLogin = defaults.bool(forKey: "launchAtLogin")
        loadLibrary()
    }

    func loadLastWallpaper() -> WallpaperConfig? {
        guard let data = UserDefaults.standard.data(forKey: "lastWallpaper"),
              let config = try? JSONDecoder().decode(WallpaperConfig.self, from: data) else {
            return nil
        }
        return config
    }

    func saveLastWallpaper(_ config: WallpaperConfig) {
        if let data = try? JSONEncoder().encode(config) {
            UserDefaults.standard.set(data, forKey: "lastWallpaper")
        }
    }

    func addToLibrary(_ config: WallpaperConfig) {
        guard !library.contains(where: { $0.id == config.id }) else { return }
        library.append(config)
        saveLibrary()
    }

    func removeFromLibrary(_ config: WallpaperConfig) {
        library.removeAll { $0.id == config.id }
        saveLibrary()
    }

    private func loadLibrary() {
        guard let data = try? Data(contentsOf: libraryURL),
              let items = try? JSONDecoder().decode([WallpaperConfig].self, from: data) else {
            library = WallpaperConfig.builtInShaders
            return
        }
        library = items
    }

    private func saveLibrary() {
        if let data = try? JSONEncoder().encode(library) {
            try? data.write(to: libraryURL, options: .atomic)
        }
    }
}
