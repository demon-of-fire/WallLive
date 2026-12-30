import Foundation

enum WallpaperKind: String, Codable, CaseIterable {
    case video
    case shader
    case web
}

struct WallpaperConfig: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var kind: WallpaperKind
    var source: String // file path, shader name, or URL
    var thumbnailName: String?

    static func video(name: String, path: String) -> WallpaperConfig {
        WallpaperConfig(id: UUID(), name: name, kind: .video, source: path)
    }

    static func shader(name: String, shaderKey: String) -> WallpaperConfig {
        WallpaperConfig(id: UUID(), name: name, kind: .shader, source: shaderKey, thumbnailName: shaderKey)
    }

    static func web(name: String, url: String) -> WallpaperConfig {
        WallpaperConfig(id: UUID(), name: name, kind: .web, source: url)
    }

    static let builtInShaders: [WallpaperConfig] = [
        .shader(name: "Plasma", shaderKey: "plasma"),
        .shader(name: "Starfield", shaderKey: "starfield"),
        .shader(name: "Aurora", shaderKey: "aurora"),
        .shader(name: "Waves", shaderKey: "waves"),
        .shader(name: "Nebula", shaderKey: "nebula"),
        .shader(name: "Rain", shaderKey: "rain"),
    ]
}
