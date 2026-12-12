import AppKit
import NotchCore

final class PanelModel: ObservableObject {
    @Published var isOpen = false
    @Published var hasNotch: Bool
    @Published var collapsedSize: CGSize
    @Published var expandedSize: CGSize
    @Published var isDropTargeted = false

    var onDragEntered: (() -> Void)?
    var onClick: (() -> Void)?
    var onOpenSettings: (() -> Void)?

    init(screen: ScreenInfo) {
        hasNotch = screen.hasNotch
        collapsedSize = NotchGeometry.collapsedRect(for: screen).size
        expandedSize = NotchGeometry.expandedRect(for: screen).size
    }

    func update(screen: ScreenInfo) {
        hasNotch = screen.hasNotch
        collapsedSize = NotchGeometry.collapsedRect(for: screen).size
        expandedSize = NotchGeometry.expandedRect(for: screen).size
    }
}
