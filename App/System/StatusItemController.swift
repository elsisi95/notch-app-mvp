import AppKit

final class StatusItemController: NSObject {
    private let item: NSStatusItem
    private let openPanel: () -> Void
    private let openSettings: () -> Void

    init(openPanel: @escaping () -> Void, openSettings: @escaping () -> Void) {
        self.openPanel = openPanel
        self.openSettings = openSettings
        self.item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()
        if let button = item.button {
            let image = NSImage(systemSymbolName: "rectangle.tophalf.inset.filled", accessibilityDescription: "Lintel")
            image?.isTemplate = true
            button.image = image
            if image == nil { button.title = "L" }
            button.setAccessibilityIdentifier("status-item")
        }
        let menu = NSMenu()
        menu.addItem(makeItem("Open Panel", #selector(openPanelAction), key: ""))
        menu.addItem(makeItem("Settings…", #selector(openSettingsAction), key: ","))
        menu.addItem(.separator())
        menu.addItem(makeItem("Quit Lintel", #selector(quitAction), key: "q"))
        item.menu = menu
    }

    private func makeItem(_ title: String, _ action: Selector, key: String) -> NSMenuItem {
        let menuItem = NSMenuItem(title: title, action: action, keyEquivalent: key)
        menuItem.target = self
        return menuItem
    }

    @objc private func openPanelAction() { openPanel() }
    @objc private func openSettingsAction() { openSettings() }
    @objc private func quitAction() { NSApp.terminate(nil) }
}
