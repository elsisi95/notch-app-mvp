import XCTest
@testable import NotchCore

final class GeometryTests: XCTestCase {
    // 14" MacBook Pro-like layout: 1512 x 982 points, notch 185 pt wide, 32 pt tall.
    let notched = ScreenInfo(id: 1, frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
                             safeAreaTop: 32,
                             auxiliaryTopLeft: CGRect(x: 0, y: 950, width: 663.5, height: 32),
                             auxiliaryTopRight: CGRect(x: 848.5, y: 950, width: 663.5, height: 32),
                             isBuiltIn: true)
    let external = ScreenInfo(id: 2, frame: CGRect(x: 1512, y: 0, width: 2560, height: 1440))

    func testNotchDetection() {
        XCTAssertTrue(notched.hasNotch)
        XCTAssertFalse(external.hasNotch)
        var noGap = notched
        noGap.auxiliaryTopRight = CGRect(x: 663.5, y: 950, width: 848.5, height: 32)
        XCTAssertFalse(noGap.hasNotch)
    }

    func testCollapsedRectMatchesNotch() {
        let rect = NotchGeometry.collapsedRect(for: notched)
        XCTAssertEqual(rect.minX, 663.5, accuracy: 0.01)
        XCTAssertEqual(rect.width, 185, accuracy: 0.01)
        XCTAssertEqual(rect.height, 32, accuracy: 0.01)
        XCTAssertEqual(rect.maxY, notched.frame.maxY, accuracy: 0.01)
    }

    func testPillOnDisplayWithoutNotch() {
        let rect = NotchGeometry.collapsedRect(for: external)
        XCTAssertEqual(rect.size, NotchGeometry.pillSize)
        XCTAssertEqual(rect.midX, external.frame.midX, accuracy: 0.01)
        XCTAssertEqual(rect.maxY, external.frame.maxY, accuracy: 0.01)
    }

    func testExpandedRectIsCentredAndHangsFromTop() {
        let rect = NotchGeometry.expandedRect(for: notched)
        XCTAssertEqual(rect.midX, NotchGeometry.collapsedRect(for: notched).midX, accuracy: 0.01)
        XCTAssertEqual(rect.maxY, notched.frame.maxY, accuracy: 0.01)
        XCTAssertEqual(rect.height, NotchGeometry.expandedContentSize.height + 32, accuracy: 0.01)
    }

    func testExpandedRectStaysOnSmallScreen() {
        let small = ScreenInfo(id: 3, frame: CGRect(x: -400, y: 200, width: 400, height: 300))
        let rect = NotchGeometry.expandedRect(for: small)
        XCTAssertGreaterThanOrEqual(rect.minX, small.frame.minX)
        XCTAssertLessThanOrEqual(rect.maxX, small.frame.maxX)
        XCTAssertLessThanOrEqual(rect.height, small.frame.height / 2 + 0.01)
        XCTAssertEqual(rect.maxY, small.frame.maxY, accuracy: 0.01)
    }

    func testExpandedRectOnSecondaryDisplayUsesItsOwnOrigin() {
        let rect = NotchGeometry.expandedRect(for: external)
        XCTAssertTrue(external.frame.contains(CGPoint(x: rect.midX, y: rect.midY)))
    }
}
