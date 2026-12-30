import AppKit
import IOKit.ps
import Combine

final class SystemMonitor {
    private let appState: AppState
    private var powerTimer: Timer?
    private var fullscreenTimer: Timer?

    init(appState: AppState) {
        self.appState = appState
    }

    func startMonitoring() {
        checkPowerState()
        powerTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.checkPowerState()
        }

        checkFullscreen()
        fullscreenTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            self?.checkFullscreen()
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWakeFromSleep),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
    }

    func stopMonitoring() {
        powerTimer?.invalidate()
        fullscreenTimer?.invalidate()
        powerTimer = nil
        fullscreenTimer = nil
    }

    private func checkPowerState() {
        let snapshot = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(snapshot).takeRetainedValue() as [CFTypeRef]

        var onBattery = false
        for source in sources {
            if let desc = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any],
               let state = desc[kIOPSPowerSourceStateKey] as? String {
                onBattery = (state == kIOPSBatteryPowerValue)
            }
        }

        DispatchQueue.main.async { [weak self] in
            self?.appState.isOnBattery = onBattery
        }
    }

    private func checkFullscreen() {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let windowList = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return
        }

        let mainScreen = NSScreen.main ?? NSScreen.screens.first
        guard let screenFrame = mainScreen?.frame else { return }

        var hasFullscreen = false
        for window in windowList {
            guard let ownerName = window[kCGWindowOwnerName as String] as? String,
                  ownerName != "Window Server",
                  ownerName != "Dock",
                  ownerName != "WallLive",
                  let boundsDict = window[kCGWindowBounds as String] as? [String: CGFloat],
                  let layer = window[kCGWindowLayer as String] as? Int,
                  layer == 0 else {
                continue
            }

            let w = boundsDict["Width"] ?? 0
            let h = boundsDict["Height"] ?? 0
            if w >= screenFrame.width && h >= screenFrame.height {
                hasFullscreen = true
                break
            }
        }

        DispatchQueue.main.async { [weak self] in
            self?.appState.isFullscreenAppActive = hasFullscreen
        }
    }

    @objc private func handleWakeFromSleep() {
        checkPowerState()
        checkFullscreen()
    }
}
