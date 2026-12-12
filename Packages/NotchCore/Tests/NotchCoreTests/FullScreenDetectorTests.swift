import XCTest
@testable import NotchCore

final class FullScreenDetectorTests: XCTestCase {
    // Primary built-in display with a notch, plus a taller monitor to its right.
    let builtIn = ScreenInfo(id: 1, frame: CGRect(x: 0, y: 0, width: 1512, height: 982), safeAreaTop: 38,
                             isBuiltIn: true)
    let monitor = ScreenInfo(id: 2, frame: CGRect(x: 1512, y: 0, width: 2560, height: 1440))
    let primaryHeight: CGFloat = 982

    private func window(_ n: Int, layer: Int = 0, _ rect: CGRect, alpha: Double = 1) -> WindowSnapshot {
        WindowSnapshot(windowNumber: n, ownerPID: 100, layer: layer, bounds: rect, alpha: alpha)
    }

    private var menuBarOnBuiltIn: WindowSnapshot { window(90, layer: 24, CGRect(x: 0, y: 0, width: 1512, height: 38)) }

    func testCoordinateConversion() {
        let rect = FullScreenDetector.windowListRect(forScreenFrame: monitor.frame, primaryHeight: primaryHeight)
        XCTAssertEqual(rect, CGRect(x: 1512, y: -458, width: 2560, height: 1440))
    }

    func testNoFullScreenOnNormalDesktop() {
        let windows = [menuBarOnBuiltIn, window(1, CGRect(x: 100, y: 100, width: 800, height: 600))]
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [builtIn, monitor], windows: windows,
                                                             primaryHeight: primaryHeight), [])
    }

    func testWindowCoveringWholeMonitorIsFullScreen() {
        let windows = [menuBarOnBuiltIn, window(1, CGRect(x: 1512, y: -458, width: 2560, height: 1440))]
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [builtIn, monitor], windows: windows,
                                                             primaryHeight: primaryHeight), [2])
    }

    func testFullScreenBelowNotchNeedsMenuBarGone() {
        let belowNotch = window(1, CGRect(x: 0, y: 38, width: 1512, height: 944))
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [builtIn], windows: [belowNotch],
                                                             primaryHeight: primaryHeight), [1])
        // Same frame with the menu bar showing is a zoomed window, not full screen.
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [builtIn], windows: [belowNotch, menuBarOnBuiltIn],
                                                             primaryHeight: primaryHeight), [])
    }

    func testIgnoresOwnPanelsHiddenWindowsAndOtherLayers() {
        let full = CGRect(x: 1512, y: -458, width: 2560, height: 1440)
        let windows = [window(5, full), window(6, full, alpha: 0), window(7, layer: 25, full)]
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [monitor], windows: windows,
                                                             primaryHeight: primaryHeight, ignoring: [5]), [])
    }

    func testToleranceForRounding() {
        let windows = [window(1, CGRect(x: 1512.5, y: -457, width: 2559, height: 1441))]
        XCTAssertEqual(FullScreenDetector.fullScreenDisplays(screens: [monitor], windows: windows,
                                                             primaryHeight: primaryHeight), [2])
    }
}
