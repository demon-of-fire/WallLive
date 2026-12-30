import SwiftUI

struct GalleryView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedKind: WallpaperKind?
    @State private var searchText = ""

    private var filtered: [WallpaperConfig] {
        var items = appState.library
        if let kind = selectedKind {
            items = items.filter { $0.kind == kind }
        }
        if !searchText.isEmpty {
            items = items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return items
    }

    private let columns = [
        GridItem(.adaptive(minimum: 150, maximum: 180), spacing: 14)
    ]

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider().opacity(0.3)
            if filtered.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(filtered) { item in
                            WallpaperCard(config: item, isActive: appState.currentWallpaper?.id == item.id)
                                .environmentObject(appState)
                        }
                    }
                    .padding(16)
                }
            }
        }
    }

    private var toolbar: some View {
        HStack(spacing: 0) {
            HStack(spacing: 2) {
                pill("All", selected: selectedKind == nil) { selectedKind = nil }
                pill("Shaders", selected: selectedKind == .shader) { selectedKind = .shader }
                pill("Videos", selected: selectedKind == .video) { selectedKind = .video }
                pill("Web", selected: selectedKind == .web) { selectedKind = .web }
            }
            .padding(3)
            .background(.quaternary.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 7))

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                TextField("Search", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .frame(width: 100)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(.quaternary.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func pill(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? .primary : .secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(selected ? Color(nsColor: .controlBackgroundColor) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 5))
                .shadow(color: selected ? Color.black.opacity(0.06) : Color.clear, radius: 1, y: 1)
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 32))
                .foregroundStyle(.quaternary)
            Text("Nothing here")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            Text("drop a video or paste a URL from the menu bar")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

struct WallpaperCard: View {
    let config: WallpaperConfig
    let isActive: Bool
    @EnvironmentObject var appState: AppState
    @State private var hovered = false

    var body: some View {
        Button {
            NotificationCenter.default.post(name: .applyWallpaper, object: config)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    cardVisual
                        .frame(height: 95)

                    if isActive {
                        HStack(spacing: 3) {
                            Circle().fill(.green).frame(width: 5, height: 5)
                            Text("LIVE")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.black.opacity(0.5))
                        .clipShape(Capsule())
                        .padding(6)
                    }

                    if hovered && !isActive {
                        Color.black.opacity(0.3)
                        Image(systemName: "play.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(config.name)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                        .foregroundStyle(.primary)
                    Text(config.kind.rawValue.uppercased())
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.tertiary)
                }
                .padding(.top, 7)
                .padding(.horizontal, 2)
            }
        }
        .buttonStyle(.plain)
        .onHover { hovered = $0 }
        .contextMenu {
            Button("Apply") {
                NotificationCenter.default.post(name: .applyWallpaper, object: config)
            }
            if config.kind != .shader {
                Divider()
                Button("Remove", role: .destructive) {
                    appState.removeFromLibrary(config)
                }
            }
        }
    }

    @ViewBuilder
    private var cardVisual: some View {
        switch config.kind {
        case .shader:
            shaderPreview(config.source)
        case .video:
            ZStack {
                Color(nsColor: NSColor(red: 0.08, green: 0.08, blue: 0.1, alpha: 1))
                VStack(spacing: 4) {
                    Image(systemName: "film")
                        .font(.system(size: 18))
                    Text(config.name)
                        .font(.system(size: 9))
                }
                .foregroundStyle(.white.opacity(0.25))
            }
        case .web:
            ZStack {
                Color(nsColor: NSColor(red: 0.1, green: 0.1, blue: 0.12, alpha: 1))
                VStack(spacing: 4) {
                    Image(systemName: "globe")
                        .font(.system(size: 18))
                    Text(URL(string: config.source)?.host ?? config.source)
                        .font(.system(size: 9))
                        .lineLimit(1)
                }
                .foregroundStyle(.white.opacity(0.25))
            }
        }
    }

    private func shaderPreview(_ key: String) -> some View {
        let (c1, c2, c3): (Color, Color, Color) = {
            switch key {
            case "plasma":   return (Color(red: 0.55, green: 0.05, blue: 0.35),
                                     Color(red: 0.3, green: 0.15, blue: 0.6),
                                     Color(red: 0.15, green: 0.35, blue: 0.75))
            case "starfield": return (Color(red: 0.01, green: 0.01, blue: 0.04),
                                      Color(red: 0.05, green: 0.04, blue: 0.12),
                                      Color(red: 0.02, green: 0.02, blue: 0.06))
            case "aurora":   return (Color(red: 0.01, green: 0.03, blue: 0.06),
                                     Color(red: 0.05, green: 0.3, blue: 0.2),
                                     Color(red: 0.1, green: 0.15, blue: 0.4))
            case "waves":    return (Color(red: 0.0, green: 0.06, blue: 0.12),
                                     Color(red: 0.0, green: 0.25, blue: 0.35),
                                     Color(red: 0.0, green: 0.1, blue: 0.2))
            case "nebula":   return (Color(red: 0.12, green: 0.03, blue: 0.18),
                                     Color(red: 0.25, green: 0.08, blue: 0.12),
                                     Color(red: 0.08, green: 0.05, blue: 0.2))
            case "rain":     return (Color(red: 0.04, green: 0.04, blue: 0.08),
                                     Color(red: 0.1, green: 0.12, blue: 0.18),
                                     Color(red: 0.06, green: 0.08, blue: 0.14))
            default:         return (.gray, .black, .gray)
            }
        }()
        return ZStack {
            LinearGradient(colors: [c1, c2], startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [c3.opacity(0.6), .clear], center: .bottomTrailing,
                           startRadius: 0, endRadius: 120)
        }
    }
}
