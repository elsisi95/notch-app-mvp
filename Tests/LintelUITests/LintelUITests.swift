import XCTest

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
