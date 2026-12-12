import AppKit
import NotchCore

/// Keeps one panel per display that should show one, following settings and display changes.
final class PanelManager {
    var onOpenSettings: (() -> Void)?

    private var controllers: [UInt32: PanelController] = [:]
    private var settings: AppSettings
    private let media: MediaController
    private let shelf: ShelfController
    private var screenObserver: NSObjectProtocol?
    private var wakeObserver: NSObjectProtocol?
    private var pointerMonitor: Any?
    private var clickOutsideMonitor: Any?
    private var lastPointerScreen: UInt32?
    private let fullScreen = FullScreenWatcher()

    init(settings: AppSettings, media: MediaController, shelf: ShelfController) {
        self.settings = settings
        self.media = media
        self.shelf = shelf
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
                self?.reload()
            }
        // After sleep, displays can come back with new frames or IDs; rebuild the panels once.
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self?.reload()
                    self?.fullScreen.check()
                }
            }
        fullScreen.ignoredWindows = { [weak self] in
            Set(self?.controllers.values.map(\.windowNumber) ?? [])
        }
        fullScreen.onChange = { [weak self] _ in self?.applyFullScreen() }
        updatePointerMonitor()
        updateFullScreenWatcher()
    }

    deinit {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        if let pointerMonitor { NSEvent.removeMonitor(pointerMonitor) }
        if let clickOutsideMonitor { NSEvent.removeMonitor(clickOutsideMonitor) }
        fullScreen.stop()
    }

    var panelCount: Int { controllers.count }

    func apply(settings: AppSettings) {
        self.settings = settings
        updatePointerMonitor()
        reload()
        updateFullScreenWatcher()
    }

    private func updateFullScreenWatcher() {
        if settings.hideInFullScreen {
            fullScreen.start()
        } else {
            fullScreen.stop()
        }
        applyFullScreen()
    }

    private func applyFullScreen() {
        let covered = settings.hideInFullScreen ? fullScreen.fullScreenDisplays : []
        for (id, controller) in controllers {
            controller.setHiddenForFullScreen(covered.contains(id))
        }
        updateClickOutsideMonitor()
    }

    func reload() {
        let screens = ScreenReader.allScreens()
        let ids = DisplayPolicy.displaysToShow(screens: screens, mode: settings.displayMode,
                                               pointer: NSEvent.mouseLocation,
                                               showOnDisplaysWithoutNotch: settings.showOnDisplaysWithoutNotch)
        let wanted = Set(ids)
        for (id, controller) in controllers where !wanted.contains(id) {
            controller.teardown()
            controllers[id] = nil
        }
        for info in screens where wanted.contains(info.id) {
            if let existing = controllers[info.id] {
                existing.update(screen: info, settings: settings)
            } else {
                let controller = PanelController(screen: info, settings: settings, media: media, shelf: shelf,
                                                 openSettings: { [weak self] in self?.onOpenSettings?() })
                controller.onOpenStateChange = { [weak self] _ in self?.updateClickOutsideMonitor() }
                controllers[info.id] = controller
            }
        }
        applyFullScreen()
    }

    /// The panel on the display with the pointer, else any panel.
    private var mainController: PanelController? {
        let screens = ScreenReader.allScreens()
        if let id = DisplayPolicy.screen(containing: NSEvent.mouseLocation, in: screens), let c = controllers[id] {
            return c
        }
        return controllers.values.sorted { $0.screenID < $1.screenID }.first
    }

    func openMain() { mainController?.open() }
    func toggleMain() { mainController?.toggle() }
    func closeAll() { controllers.values.forEach { $0.close() } }

    private func updatePointerMonitor() {
        let needsMonitor = settings.displayMode == .pointerDisplay
        if needsMonitor, pointerMonitor == nil {
            // Mouse-moved global monitoring needs no permission. It only runs while the pointer moves.
            pointerMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
                self?.pointerMoved()
            }
        } else if !needsMonitor, let monitor = pointerMonitor {
            NSEvent.removeMonitor(monitor)
            pointerMonitor = nil
        }
    }

    private func pointerMoved() {
        let id = DisplayPolicy.screen(containing: NSEvent.mouseLocation, in: ScreenReader.allScreens())
        guard id != lastPointerScreen else { return }
        lastPointerScreen = id
        reload()
    }

    private func updateClickOutsideMonitor() {
        let anyOpen = controllers.values.contains { $0.isOpen }
        if anyOpen, clickOutsideMonitor == nil {
            clickOutsideMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                self?.controllers.values.forEach { $0.close() }
            }
        } else if !anyOpen, let monitor = clickOutsideMonitor {
            NSEvent.removeMonitor(monitor)
            clickOutsideMonitor = nil
        }
    }
}
