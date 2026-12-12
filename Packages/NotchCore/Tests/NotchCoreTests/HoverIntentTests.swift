import XCTest
@testable import NotchCore

final class HoverIntentTests: XCTestCase {
    func testHoverOpensOnlyAfterDelay() {
        var h = HoverIntent(mode: .hover, openDelay: 0.15, closeDelay: 0.3)
        XCTAssertEqual(h.pointerEntered(at: 10), .scheduleCheck(after: 0.15))
        XCTAssertFalse(h.isOpen)
        guard case .scheduleCheck(let remaining) = h.tick(at: 10.05) else { return XCTFail("expected a reschedule") }
        XCTAssertEqual(remaining, 0.1, accuracy: 0.001)
        XCTAssertEqual(h.tick(at: 10.15), .open)
        XCTAssertTrue(h.isOpen)
    }

    func testBriefPassOverDoesNotOpen() {
        var h = HoverIntent(mode: .hover, openDelay: 0.15)
        _ = h.pointerEntered(at: 1)
        XCTAssertEqual(h.pointerExited(at: 1.05), .none)
        XCTAssertEqual(h.tick(at: 1.2), .none)
        XCTAssertEqual(h.state, .closed)
    }

    func testCloseIsDelayedAndCancelledByReentry() {
        var h = HoverIntent(mode: .hover, openDelay: 0, closeDelay: 0.3)
        XCTAssertEqual(h.pointerEntered(at: 0), .open)
        XCTAssertEqual(h.pointerExited(at: 1), .scheduleCheck(after: 0.3))
        XCTAssertTrue(h.isOpen)
        XCTAssertEqual(h.pointerEntered(at: 1.1), .none)
        XCTAssertEqual(h.tick(at: 1.4), .none)
        XCTAssertEqual(h.state, .open)
        XCTAssertEqual(h.pointerExited(at: 2), .scheduleCheck(after: 0.3))
        XCTAssertEqual(h.tick(at: 2.3), .close)
        XCTAssertEqual(h.state, .closed)
    }

    func testClickModeIgnoresHover() {
        var h = HoverIntent(mode: .click)
        XCTAssertEqual(h.pointerEntered(at: 0), .none)
        XCTAssertEqual(h.clicked(at: 0.1), .open)
        XCTAssertEqual(h.clicked(at: 0.2), .close)
    }

    func testClickWhilePendingOpensImmediately() {
        var h = HoverIntent(mode: .hover, openDelay: 0.5)
        _ = h.pointerEntered(at: 0)
        XCTAssertEqual(h.clicked(at: 0.1), .open)
        XCTAssertEqual(h.tick(at: 0.5), .none)
    }

    func testDragOpensImmediatelyEvenInClickMode() {
        var h = HoverIntent(mode: .click)
        XCTAssertEqual(h.dragEntered(at: 0), .open)
        XCTAssertEqual(h.dragEntered(at: 0.1), .none)
    }

    func testForceClose() {
        var h = HoverIntent(mode: .hover, openDelay: 0)
        _ = h.pointerEntered(at: 0)
        XCTAssertEqual(h.forceClose(), .close)
        XCTAssertEqual(h.forceClose(), .none)
    }

    func testNegativeDelaysClampToZero() {
        let h = HoverIntent(mode: .hover, openDelay: -1, closeDelay: -1)
        XCTAssertEqual(h.openDelay, 0)
        XCTAssertEqual(h.closeDelay, 0)
    }
}
