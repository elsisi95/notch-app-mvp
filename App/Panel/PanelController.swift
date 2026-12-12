import AppKit
import SwiftUI
import NotchCore

/// One panel on one display.
final class PanelController {
    let screenID: UInt32
    var onOpenStateChange: ((Bool) -> Void)?

    private(set) var screen: ScreenInfo
    private let panel: NotchPanel
    private let model: PanelModel
    private let hostingView: TrackingHostingView<NotchRootView>
    private var hover: HoverIntent
    private var pendingCheck: DispatchWorkItem?
    private var pendingCollapse: DispatchWorkItem?
    private let collapseAnimationTime: TimeInterval = 0.28
    /// True while a full-screen app covers this display and the user wants the panel out of the way.
    private(set) var isHiddenForFullScreen = false

    init(screen: ScreenInfo, settings: AppSettings, media: MediaController, shelf: ShelfController,
         openSettings: @escaping () -> Void) {
        self.screenID = screen.id
        self.screen = screen
        self.model = PanelModel(screen: screen)
        self.hover = HoverIntent(mode: settings.openMode, openDelay: settings.hoverDelay)
        self.panel = NotchPanel(frame: NotchGeometry.collapsedRect(for: screen))
        self.hostingView = TrackingHostingView(rootView: NotchRootView(model: model, media: media, shelf: shelf))
        hostingView.frame = NSRect(origin: .zero, size: panel.frame.size)
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView = hostingView
        panel.collectionBehavior = NotchPanel.collectionBehavior(hideInFullScreen: settings.hideInFullScreen)

        model.onOpenSettings = openSettings
        model.onClick = { [weak self] in self?.handle { $0.clicked(at: Self.now) } }
        model.onDragEntered = { [weak self] in self?.handle { $0.dragEntered(at: Self.now) } }
        hostingView.onEnter = { [weak self] in self?.handle { $0.pointerEntered(at: Self.now) } }
        hostingView.onExit = { [weak self] in
            guard let self, !self.model.isDropTargeted else { return }
            self.handle { $0.pointerExited(at: Self.now) }
        }
        panel.orderFrontRegardless()
    }

    static var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

    var isOpen: Bool { hover.isOpen }

    func update(screen: ScreenInfo, settings: AppSettings) {
        self.screen = screen
        model.update(screen: screen)
        hover.mode = settings.openMode
        hover.openDelay = settings.hoverDelay
        panel.collectionBehavior = NotchPanel.collectionBehavior(hideInFullScreen: settings.hideInFullScreen)
        let frame = hover.isOpen ? NotchGeometry.expandedRect(for: screen) : NotchGeometry.collapsedRect(for: screen)
        panel.setFrame(frame, display: true)
        if !isHiddenForFullScreen { panel.orderFrontRegardless() }
    }

    var windowNumber: Int { panel.windowNumber }

    /// Hides the panel while a full-screen app covers this display, and brings it back afterwards.
    func setHiddenForFullScreen(_ hidden: Bool) {
        guard hidden != isHiddenForFullScreen else { return }
        isHiddenForFullScreen = hidden
        if hidden {
            close()
            panel.orderOut(nil)
        } else {
            panel.orderFrontRegardless()
        }
    }

    func open() {
        guard !hover.isOpen, !isHiddenForFullScreen else { return }
        handle { $0.clicked(at: Self.now) }
    }

    func close() {
        let effect = hover.forceClose()
        apply(effect)
    }

    func toggle() {
        guard !isHiddenForFullScreen else { return }
        handle { $0.clicked(at: Self.now) }
    }

    func teardown() {
        pendingCheck?.cancel()
        pendingCollapse?.cancel()
        panel.orderOut(nil)
        panel.close()
    }

    private func handle(_ event: (inout HoverIntent) -> HoverEffect) {
        let effect = event(&hover)
        apply(effect)
    }

    private func apply(_ effect: HoverEffect) {
        switch effect {
        case .none:
            break
        case .open:
            pendingCheck?.cancel()
            expand()
        case .close:
            pendingCheck?.cancel()
            collapse()
        case .scheduleCheck(let delay):
            pendingCheck?.cancel()
            let work = DispatchWorkItem { [weak self] in
                guard let self else { return }
                let effect = self.hover.tick(at: Self.now)
                self.apply(effect)
            }
            pendingCheck = work
            DispatchQueue.main.asyncAfter(deadline: .now() + max(0.01, delay), execute: work)
        }
    }

    private func expand() {
        pendingCollapse?.cancel()
        panel.setFrame(NotchGeometry.expandedRect(for: screen), display: true)
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { model.isOpen = true }
        onOpenStateChange?(true)
    }

    private func collapse() {
        withAnimation(.easeInOut(duration: 0.22)) { model.isOpen = false }
        pendingCollapse?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.hover.isOpen else { return }
            self.panel.setFrame(NotchGeometry.collapsedRect(for: self.screen), display: true)
        }
        pendingCollapse = work
        DispatchQueue.main.asyncAfter(deadline: .now() + collapseAnimationTime, execute: work)
        onOpenStateChange?(false)
    }
}
