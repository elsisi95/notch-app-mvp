import XCTest
@testable import NotchCore

final class DisplayPolicyTests: XCTestCase {
    let builtIn = ScreenInfo(id: 1, frame: CGRect(x: 0, y: 0, width: 1512, height: 982), safeAreaTop: 32,
                             auxiliaryTopLeft: CGRect(x: 0, y: 950, width: 663, height: 32),
                             auxiliaryTopRight: CGRect(x: 849, y: 950, width: 663, height: 32), isBuiltIn: true)
    let monitor = ScreenInfo(id: 2, frame: CGRect(x: 1512, y: 0, width: 2560, height: 1440))
    let monitor2 = ScreenInfo(id: 3, frame: CGRect(x: -1920, y: 0, width: 1920, height: 1080))

    func testBuiltInOnly() {
        XCTAssertEqual(DisplayPolicy.displaysToShow(screens: [monitor, builtIn], mode: .builtInOnly,
                                                    pointer: nil, showOnDisplaysWithoutNotch: true), [1])
    }

    func testBuiltInOnlyFallsBackToMainWhenLidClosed() {
        XCTAssertEqual(DisplayPolicy.displaysToShow(screens: [monitor, monitor2], mode: .builtInOnly,
                                                    pointer: nil, showOnDisplaysWithoutNotch: true), [2])
    }

    func testAllDisplays() {
        XCTAssertEqual(DisplayPolicy.displaysToShow(screens: [builtIn, monitor, monitor2], mode: .allDisplays,
                                                    pointer: nil, showOnDisplaysWithoutNotch: true), [1, 2, 3])
    }

    func testAllDisplaysNotchOnly() {
        XCTAssertEqual(DisplayPolicy.displaysToShow(screens: [builtIn, monitor, monitor2], mode: .allDisplays,
                                                    pointer: nil, showOnDisplaysWithoutNotch: false), [1])
    }

    func testPointerDisplay() {
        let ids = DisplayPolicy.displaysToShow(screens: [builtIn, monitor, monitor2], mode: .pointerDisplay,
                                               pointer: CGPoint(x: 2000, y: 700), showOnDisplaysWithoutNotch: true)
        XCTAssertEqual(ids, [2])
    }

    func testPointerAtTopEdgeCounts() {
        let ids = DisplayPolicy.displaysToShow(screens: [builtIn, monitor], mode: .pointerDisplay,
                                               pointer: CGPoint(x: 756, y: 982), showOnDisplaysWithoutNotch: true)
        XCTAssertEqual(ids, [1])
    }

    func testPointerOffScreenFallsBackToFirst() {
        let ids = DisplayPolicy.displaysToShow(screens: [builtIn, monitor], mode: .pointerDisplay,
                                               pointer: CGPoint(x: 99999, y: 99999), showOnDisplaysWithoutNotch: true)
        XCTAssertEqual(ids, [1])
    }

    func testNoScreens() {
        XCTAssertTrue(DisplayPolicy.displaysToShow(screens: [], mode: .allDisplays, pointer: nil,
                                                   showOnDisplaysWithoutNotch: true).isEmpty)
    }

    func testNotchOnlyOnMacWithoutNotchShowsNothing() {
        XCTAssertTrue(DisplayPolicy.displaysToShow(screens: [monitor], mode: .builtInOnly, pointer: nil,
                                                   showOnDisplaysWithoutNotch: false).isEmpty)
    }
}
