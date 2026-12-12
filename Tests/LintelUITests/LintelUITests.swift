import XCTest
import CoreGraphics

final class LintelUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(_ extra: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UITest", "-SimulateNotch"] + extra
        app.launch()
        return app
    }

    private func screenshot(_ name: String, element: XCUIElement? = nil) {
        let shot = element?.screenshot() ?? XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testCollapsedPanelIsOnScreen() {
        let app = launch([])
        let collapsed = app.descendants(matching: .any)["panel-collapsed"]
        XCTAssertTrue(collapsed.waitForExistence(timeout: 10), "collapsed panel should exist")
        screenshot("01-collapsed")
        app.terminate()
    }

    func testExpandedPanelShowsMediaAndControlsWork() {
        let app = launch(["-UITestOpenPanel"])
        let title = app.staticTexts["media-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 10), "media title should show")
        XCTAssertEqual(text(of: title), "Demo Song")
        XCTAssertEqual(text(of: app.staticTexts["media-artist"]), "Demo Artist")
        screenshot("02-expanded-media")

        let playPause = app.buttons["media-playpause"]
        XCTAssertTrue(playPause.exists)
        XCTAssertEqual(playPause.label, "Pause")
        playPause.click()
        XCTAssertTrue(waitForLabel(playPause, "Play"), "button should switch to Play after pausing")

        app.buttons["media-next"].click()
        XCTAssertTrue(waitForLabel(app.staticTexts["media-title"], "Next Demo Song"))
        screenshot("03-after-controls")
        app.terminate()
    }

    func testShelfShowsSeededFilesAndClears() {
        let app = launch(["-UITestOpenPanel", "-UITestSeedShelf"])
        let items = app.descendants(matching: .any).matching(identifier: "shelf-item")
        XCTAssertTrue(items.firstMatch.waitForExistence(timeout: 10), "shelf items should show")
        XCTAssertEqual(items.count, 3)
        screenshot("04-shelf")

        app.buttons["shelf-clear"].click()
        XCTAssertTrue(app.descendants(matching: .any)["shelf-empty"].waitForExistence(timeout: 5))
        screenshot("05-shelf-empty")
        app.terminate()
    }

    func testSettingsWindow() {
        let app = launch(["-UITestShowSettings"])
        let window = app.windows["Lintel Settings"]
        XCTAssertTrue(window.waitForExistence(timeout: 10), "settings window should open")
        let fullScreen = window.descendants(matching: .any)["settings-hide-fullscreen"]
        XCTAssertTrue(fullScreen.waitForExistence(timeout: 5))
        XCTAssertEqual(toggleValue(fullScreen), 1, "hide in full screen is on by default")
        let login = window.descendants(matching: .any)["settings-login"]
        XCTAssertTrue(login.exists)
        XCTAssertEqual(toggleValue(login), 0, "open at login is off by default")
        screenshot("06-settings", element: window)

        fullScreen.click()
        XCTAssertEqual(toggleValue(fullScreen), 0)
        app.terminate()
    }

    func testPanelHidesInFullScreenAndReturns() {
        let app = launch(["-UITestFullScreenProbe"])
        XCTAssertTrue(app.windows["Full Screen Probe"].waitForExistence(timeout: 10))
        XCTAssertTrue(waitFor(timeout: 3) { self.panelIsOnScreen() }, "panel should be on screen before full screen")
        XCTAssertTrue(panelIsDrawnAtTopCentre(), "panel should be drawn before full screen")
        let hidden = waitFor(timeout: 8) { !self.panelIsOnScreen() }
        attachWindowList("fullscreen-windows")
        screenshot("07-fullscreen-hidden")
        XCTAssertTrue(hidden, "panel should leave the screen in full screen")
        XCTAssertTrue(waitFor(timeout: 10) { self.panelIsOnScreen() }, "panel should come back after full screen")
        XCTAssertTrue(waitFor(timeout: 5) { self.panelIsDrawnAtTopCentre() },
                      "the returned panel should actually be drawn, not just listed")
        screenshot("07b-after-fullscreen")
        app.terminate()
    }

    func testPanelStaysInFullScreenWhenSettingIsOff() {
        let app = launch(["-UITestFullScreenProbe", "-UITestShowInFullScreen"])
        XCTAssertTrue(app.windows["Full Screen Probe"].waitForExistence(timeout: 10))
        // Give the full-screen animation time to finish, then check the panel is still there.
        Thread.sleep(forTimeInterval: 8)
        XCTAssertTrue(panelIsOnScreen(), "panel should stay when hiding in full screen is off")
        screenshot("08-fullscreen-shown")
        app.terminate()
    }

    func testPermissionPromptWhenAutomationDenied() {
        let app = launch(["-UITestOpenPanel", "-UITestDeniedSpotify"])
        let prompt = app.descendants(matching: .any)["media-permission"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10), "denied permission should show guidance")
        XCTAssertTrue(app.descendants(matching: .any)["media-open-automation"].waitForExistence(timeout: 3),
                      "the prompt should offer a way to open System Settings")
        screenshot("09-permission-denied")
        app.terminate()
    }

    func testLaunchAtLoginToggleGivesFeedback() {
        let app = launch(["-UITestShowSettings"])
        let window = app.windows["Lintel Settings"]
        XCTAssertTrue(window.waitForExistence(timeout: 10))
        let login = window.descendants(matching: .any)["settings-login"]
        XCTAssertTrue(login.waitForExistence(timeout: 5))
        login.click()
        Thread.sleep(forTimeInterval: 1)
        let enabled = toggleValue(login) == 1
        let message = window.staticTexts.containing(NSPredicate(format: "value CONTAINS[c] %@ OR label CONTAINS[c] %@",
                                                                "Login Items", "Login Items")).count
            + window.staticTexts.containing(NSPredicate(format: "value BEGINSWITH %@ OR label BEGINSWITH %@",
                                                        "Couldn't", "Couldn't")).count
        XCTContext.runActivity(named: "launch at login result: enabled=\(enabled) messages=\(message)") { _ in }
        XCTAssertTrue(enabled || message > 0, "toggle should either turn on or explain why not")
        screenshot("10-launch-at-login", element: window)
        if enabled { login.click() }
        app.terminate()
    }

    /// True when a Lintel window at status-bar level is on screen. Window owner names are readable
    /// without Screen Recording permission.
    /// Saves the public window list (owner, layer, bounds; no titles) as evidence for the full-screen tests.
    private func attachWindowList(_ name: String) {
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        let lines = list.map { info -> String in
            let owner = info[kCGWindowOwnerName as String] as? String ?? "?"
            let layer = info[kCGWindowLayer as String] as? Int ?? 0
            let bounds = info[kCGWindowBounds as String] as? [String: Any] ?? [:]
            let b = ["X", "Y", "Width", "Height"].map { "\(bounds[$0] ?? "?")" }.joined(separator: ",")
            return "\(owner)\tlayer \(layer)\t\(b)"
        }
        let attachment = XCTAttachment(string: lines.joined(separator: "\n"))
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Samples the screen just below the top edge at the centre, where the collapsed (simulated notch)
    /// panel draws solid black over the light menu bar.
    private func panelIsDrawnAtTopCentre() -> Bool {
        let image = XCUIScreen.main.screenshot().image
        guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let data = cg.dataProvider?.data, let bytes = CFDataGetBytePtr(data) else { return false }
        let scale = CGFloat(cg.width) / image.size.width
        let x = cg.width / 2
        let y = Int(8 * scale)
        let bpp = cg.bitsPerPixel / 8
        let offset = y * cg.bytesPerRow + x * bpp
        let brightness = (Int(bytes[offset]) + Int(bytes[offset + 1]) + Int(bytes[offset + 2])) / 3
        return brightness < 60
    }

    private func panelIsOnScreen() -> Bool {
        let level = Int(CGWindowLevelForKey(.statusWindow))
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] else {
            return false
        }
        return list.contains { info in
            (info[kCGWindowOwnerName as String] as? String) == "Lintel"
                && (info[kCGWindowLayer as String] as? Int) == level
        }
    }

    private func waitFor(timeout: TimeInterval = 8, _ condition: @escaping () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }
        return condition()
    }

    private func text(of element: XCUIElement) -> String {
        if !element.label.isEmpty { return element.label }
        return element.value as? String ?? ""
    }

    private func toggleValue(_ element: XCUIElement) -> Int? {
        if let number = element.value as? NSNumber { return number.intValue }
        if let string = element.value as? String { return Int(string) }
        return nil
    }

    private func waitForLabel(_ element: XCUIElement, _ label: String, timeout: TimeInterval = 5) -> Bool {
        let predicate = NSPredicate(format: "label == %@ OR value == %@", label, label)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }
}
