import AppKit
import NotchCore

/// Tells which displays show a full-screen app. It looks only when the space, the active app or the
/// displays change (plus two short follow-up looks while the full-screen animation settles), so it adds
/// no polling and no idle CPU.
final class FullScreenWatcher {
    var onChange: ((Set<UInt32>) -> Void)?
    /// Window numbers to leave out (our own panels).
    var ignoredWindows: () -> Set<Int> = { [] }

    private(set) var fullScreenDisplays: Set<UInt32> = []
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []
    private var followUps: [DispatchWorkItem] = []

    func start() {
        guard observers.isEmpty else { return }
        let workspace = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didActivateApplicationNotification] {
            let token = workspace.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.scheduleChecks()
            }
            observers.append((workspace, token))
        }
        let token = NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                                                           object: nil, queue: .main) { [weak self] _ in
            self?.scheduleChecks()
        }
        observers.append((NotificationCenter.default, token))
        check()
    }

    func stop() {
        observers.forEach { center, token in center.removeObserver(token) }
        observers.removeAll()
        followUps.forEach { $0.cancel() }
        followUps.removeAll()
        update([])
    }

    deinit { stop() }

    private func scheduleChecks() {
        check()
        followUps.forEach { $0.cancel() }
        followUps = [0.4, 1.2].map { delay in
            let work = DispatchWorkItem { [weak self] in self?.check() }
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
            return work
        }
    }

    func check() {
        let screens = ScreenReader.allScreens()
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        let windows = Self.onScreenWindows()
        update(FullScreenDetector.fullScreenDisplays(screens: screens, windows: windows,
                                                     primaryHeight: primaryHeight, ignoring: ignoredWindows()))
    }

    private func update(_ displays: Set<UInt32>) {
        guard displays != fullScreenDisplays else { return }
        fullScreenDisplays = displays
        onChange?(displays)
    }

    static func onScreenWindows() -> [WindowSnapshot] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return [] }
        return list.compactMap { info in
            guard let number = info[kCGWindowNumber as String] as? Int,
                  let layer = info[kCGWindowLayer as String] as? Int,
                  let boundsDict = info[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsDict) else { return nil }
            let pid = (info[kCGWindowOwnerPID as String] as? Int32) ?? 0
            let alpha = (info[kCGWindowAlpha as String] as? Double) ?? 1
            return WindowSnapshot(windowNumber: number, ownerPID: pid, layer: layer, bounds: bounds, alpha: alpha)
        }
    }
}
