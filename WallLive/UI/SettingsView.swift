import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            tabBar
            Divider().opacity(0.3)

            Group {
                switch selectedTab {
                case 0:
                    GalleryView().environmentObject(appState)
                case 1:
                    performancePane
                case 2:
                    aboutPane
                default:
                    EmptyView()
                }
            }
        }
        .frame(width: 560, height: 420)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tab("Gallery", icon: "square.grid.2x2", index: 0)
            tab("Performance", icon: "gauge.medium", index: 1)
            tab("About", icon: "info.circle", index: 2)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func tab(_ title: String, icon: String, index: Int) -> some View {
        Button {
            selectedTab = index
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11))
                Text(title)
                    .font(.system(size: 12, weight: selectedTab == index ? .semibold : .regular))
            }
            .foregroundStyle(selectedTab == index ? .primary : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedTab == index ? Color.primary.opacity(0.06) : .clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    private var performancePane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                settingsGroup("Rendering") {
                    settingsRow("Frame rate (plugged in)") {
                        Picker("", selection: $appState.targetFPS) {
                            Text("15").tag(15)
                            Text("24").tag(24)
                            Text("30").tag(30)
                            Text("60").tag(60)
                        }
                        .labelsHidden()
                        .frame(width: 70)
                    }
                    Divider().opacity(0.2)
                    settingsRow("Frame rate (battery)") {
                        Picker("", selection: $appState.batteryFPS) {
                            Text("10").tag(10)
                            Text("15").tag(15)
                            Text("24").tag(24)
                            Text("30").tag(30)
                        }
                        .labelsHidden()
                        .frame(width: 70)
                    }
                }

                settingsGroup("Power") {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Pause on battery")
                                .font(.system(size: 13))
                            Text("Stop rendering when unplugged")
                                .font(.system(size: 11))
                                .foregroundStyle(.tertiary)
                        }
                        Spacer()
                        Toggle("", isOn: $appState.pauseOnBattery)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .controlSize(.small)
                    }
                    Divider().opacity(0.2)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Pause on fullscreen")
                                .font(.system(size: 13))
                            Text("Stop when desktop is covered")
                                .font(.system(size: 11))
                                .foregroundStyle(.tertiary)
                        }
                        Spacer()
                        Toggle("", isOn: $appState.pauseOnFullscreen)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .controlSize(.small)
                    }
                }

                settingsGroup("Audio") {
                    HStack(spacing: 10) {
                        Button {
                            appState.volume = appState.volume == 0 ? 0.5 : 0
                        } label: {
                            Image(systemName: appState.volume == 0 ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .frame(width: 20)
                        }
                        .buttonStyle(.plain)

                        Slider(value: $appState.volume, in: 0...1)

                        Text("\(Int(appState.volume * 100))%")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .frame(width: 32, alignment: .trailing)
                    }
                }
            }
            .padding(20)
        }
    }

    private func settingsGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(.tertiary)
                .padding(.leading, 2)

            VStack(spacing: 10) {
                content()
            }
            .padding(14)
            .background(.quaternary.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private func settingsRow<Content: View>(_ label: String, @ViewBuilder trailing: () -> Content) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
            Spacer()
            trailing()
        }
    }

    private var aboutPane: some View {
        VStack(spacing: 16) {
            Spacer()

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.15, green: 0.1, blue: 0.3), Color(red: 0.05, green: 0.15, blue: 0.2)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                Image(systemName: "sparkles")
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 4) {
                Text("WallLive")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Text("1.0.0")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }

            Text("Animated wallpapers for macOS.\nBuilt with Metal, AVFoundation, and WebKit.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            VStack(spacing: 6) {
                statusRow("Power", value: appState.isOnBattery ? "Battery" : "AC")
                statusRow("Fullscreen", value: appState.isFullscreenAppActive ? "Detected" : "None")
                statusRow("FPS", value: "\(appState.effectiveFPS)")
                statusRow("State", value: appState.isPausedBySystem ? "Paused" : (appState.isActive ? "Running" : "Idle"))
            }
            .padding(14)
            .background(.quaternary.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .frame(width: 220)

            Spacer()

            Toggle("Launch at login", isOn: $appState.launchAtLogin)
                .toggleStyle(.switch)
                .controlSize(.small)
                .font(.system(size: 12))
                .padding(.bottom, 8)
        }
        .padding(20)
    }

    private func statusRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, design: .monospaced))
        }
    }
}
