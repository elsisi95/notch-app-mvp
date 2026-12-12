import AppKit

/// Helpers that only run when UI tests or CI measurements pass launch arguments.
final class UITestSupport {
    private var probeWindow: NSWindow?

    /// Opens a normal window and puts it into full screen, so tests can check that the panel hides.
    func openFullScreenProbe() {
        NSApp.setActivationPolicy(.regular)
        let window = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 480, height: 320),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable],
                              backing: .buffered, defer: false)
        window.title = "Full Screen Probe"
        window.collectionBehavior = [.fullScreenPrimary]
        window.isReleasedWhenClosed = false
        probeWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        // Enter full screen after 4 s (so tests can see the panel first), leave it 8 s later.
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            window.toggleFullScreen(nil)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 12) {
            if window.styleMask.contains(.fullScreen) { window.toggleFullScreen(nil) }
        }
    }

    /// Opens and closes the panel and fills and empties the shelf many times, then writes a marker file.
    func runStress(panels: PanelManager, shelf: ShelfController) {
        var remaining = 300
        func step() {
            guard remaining > 0 else {
                panels.closeAll()
                shelf.clear()
                let marker = FileManager.default.temporaryDirectory.appendingPathComponent("stress-done")
                try? Data().write(to: marker)
                NSLog("LINTEL_STRESS_DONE")
                return
            }
            remaining -= 1
            panels.toggleMain()
            if remaining % 10 == 0 {
                shelf.seedForUITests()
                shelf.clear()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: step)
        }
        step()
    }
}
