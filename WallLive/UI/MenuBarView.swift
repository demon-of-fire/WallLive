import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @State private var hoveredAction: String?

    var body: some View {
        VStack(spacing: 0) {
            nowPlaying
            Divider().opacity(0.4)
            actionList
            Divider().opacity(0.4)
            footer
        }
        .frame(width: 300)
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private var nowPlaying: some View {
        if let wp = appState.currentWallpaper {
            HStack(spacing: 10) {
                wallpaperThumb(wp)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 3) {
                    Text(wp.name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        kindBadge(wp.kind)

                        if appState.isPausedBySystem {
                            Text("PAUSED")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(.orange)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(.orange.opacity(0.12))
                                .clipShape(Capsule())
                        } else {
                            Text("\(appState.effectiveFPS) fps")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer()

                Button {
                    NotificationCenter.default.post(name: .stopWallpaper, object: nil)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Stop wallpaper")
            }
            .padding(14)
        } else {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("WallLive")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                    Text("Pick something from the gallery")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
                Spacer()
            }
            .padding(14)
        }
    }

    private var actionList: some View {
        VStack(spacing: 1) {
            actionRow(icon: "square.grid.2x2", label: "Browse Gallery", id: "gallery") {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            }
            actionRow(icon: "film.stack", label: "Import Video", id: "video") {
                importVideo()
            }
            actionRow(icon: "link", label: "Add Web URL", id: "web") {
                importWeb()
            }
        }
        .padding(.vertical, 4)
    }

    private func actionRow(icon: String, label: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(hoveredAction == id ? .primary : .secondary)
                    .frame(width: 18)
                Text(label)
                    .font(.system(size: 13))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.quaternary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(hoveredAction == id ? Color.primary.opacity(0.06) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredAction = $0 ? id : nil }
    }

    private var footer: some View {
        HStack(spacing: 8) {
            if appState.isOnBattery {
                HStack(spacing: 3) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 8))
                    Text("Battery")
                        .font(.system(size: 10))
                }
                .foregroundStyle(.orange.opacity(0.8))
            }

            Spacer()

            Button("Quit WallLive") {
                NSApp.terminate(nil)
            }
            .font(.system(size: 11))
            .buttonStyle(.plain)
            .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func kindBadge(_ kind: WallpaperKind) -> some View {
        let (label, color): (String, Color) = {
            switch kind {
            case .video: return ("VIDEO", .teal)
            case .shader: return ("SHADER", .indigo)
            case .web: return ("WEB", .mint)
            }
        }()
        return Text(label)
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundStyle(color)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(color.opacity(0.1))
            .clipShape(Capsule())
    }

    @ViewBuilder
    private func wallpaperThumb(_ config: WallpaperConfig) -> some View {
        switch config.kind {
        case .shader:
            shaderGradient(config.source)
        case .video:
            ZStack {
                Color.black
                Image(systemName: "play.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.5))
            }
        case .web:
            ZStack {
                LinearGradient(colors: [.gray.opacity(0.3), .gray.opacity(0.1)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: "globe")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func shaderGradient(_ key: String) -> some View {
        let colors: [Color] = {
            switch key {
            case "plasma": return [Color(red: 0.6, green: 0.1, blue: 0.4), Color(red: 0.2, green: 0.3, blue: 0.8)]
            case "starfield": return [Color(red: 0.02, green: 0.02, blue: 0.08), Color(red: 0.1, green: 0.08, blue: 0.2)]
            case "aurora": return [Color(red: 0.02, green: 0.05, blue: 0.08), Color(red: 0.1, green: 0.5, blue: 0.3)]
            case "waves": return [Color(red: 0.0, green: 0.1, blue: 0.15), Color(red: 0.0, green: 0.4, blue: 0.5)]
            case "nebula": return [Color(red: 0.15, green: 0.05, blue: 0.2), Color(red: 0.3, green: 0.1, blue: 0.15)]
            case "rain": return [Color(red: 0.05, green: 0.05, blue: 0.1), Color(red: 0.15, green: 0.18, blue: 0.25)]
            default: return [.gray, .black]
            }
        }()
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private func importVideo() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie, .mpeg4Movie, .quickTimeMovie]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            let config = WallpaperConfig.video(
                name: url.deletingPathExtension().lastPathComponent,
                path: url.path
            )
            appState.addToLibrary(config)
            NotificationCenter.default.post(name: .applyWallpaper, object: config)
        }
    }

    private func importWeb() {
        let alert = NSAlert()
        alert.messageText = "Add Web Wallpaper"
        alert.informativeText = "Paste any URL. Works with Three.js scenes, CSS animations, videos."
        alert.addButton(withTitle: "Set as Wallpaper")
        alert.addButton(withTitle: "Cancel")

        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.placeholderString = "https://"
        alert.accessoryView = field

        if alert.runModal() == .alertFirstButtonReturn {
            let urlString = field.stringValue
            guard !urlString.isEmpty else { return }
            let host = URL(string: urlString)?.host ?? urlString
            let config = WallpaperConfig.web(name: host, url: urlString)
            appState.addToLibrary(config)
            NotificationCenter.default.post(name: .applyWallpaper, object: config)
        }
    }
}

extension Notification.Name {
    static let applyWallpaper = Notification.Name("WallLive.applyWallpaper")
    static let stopWallpaper = Notification.Name("WallLive.stopWallpaper")
}
