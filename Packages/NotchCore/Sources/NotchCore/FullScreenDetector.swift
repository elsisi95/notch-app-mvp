import CoreGraphics

/// A window as the public window list reports it. Bounds use the window list's coordinates:
/// origin at the top left of the primary display, y growing down.
public struct WindowSnapshot: Equatable {
    public var windowNumber: Int
    public var ownerPID: Int32
    public var layer: Int
    public var bounds: CGRect
    public var alpha: Double

    public init(windowNumber: Int, ownerPID: Int32, layer: Int, bounds: CGRect, alpha: Double = 1) {
        self.windowNumber = windowNumber
        self.ownerPID = ownerPID
        self.layer = layer
        self.bounds = bounds
        self.alpha = alpha
    }
}

/// Works out which displays show a full-screen app, from the public window list only
/// (bounds and layers need no permission; window titles are never read).
public enum FullScreenDetector {
    /// kCGNormalWindowLevel and kCGMainMenuWindowLevel.
    public static let normalLayer = 0
    public static let menuBarLayer = 24

    /// Converts a Cocoa screen frame (origin bottom left) to window-list coordinates.
    public static func windowListRect(forScreenFrame frame: CGRect, primaryHeight: CGFloat) -> CGRect {
        CGRect(x: frame.minX, y: primaryHeight - frame.maxY, width: frame.width, height: frame.height)
    }

    public static func fullScreenDisplays(screens: [ScreenInfo], windows: [WindowSnapshot],
                                          primaryHeight: CGFloat, ignoring ignored: Set<Int> = [],
                                          tolerance: CGFloat = 2) -> Set<UInt32> {
        var result = Set<UInt32>()
        let candidates = windows.filter {
            $0.layer == normalLayer && $0.alpha > 0.01 && !ignored.contains($0.windowNumber)
        }
        for screen in screens {
            let display = windowListRect(forScreenFrame: screen.frame, primaryHeight: primaryHeight)
            // A window covering the whole display, menu bar area included, is a full-screen app.
            if candidates.contains(where: { matches($0.bounds, display, tolerance) }) {
                result.insert(screen.id)
                continue
            }
            // On a notched display, full-screen apps sit below the camera housing. A zoomed window has
            // the same frame, so this case also needs the menu bar to be gone from that display.
            guard screen.safeAreaTop > 0 else { continue }
            let menuBarStrip = CGRect(x: display.minX, y: display.minY, width: display.width,
                                      height: max(screen.safeAreaTop, 1))
            let menuBarShown = windows.contains {
                $0.layer == menuBarLayer && $0.alpha > 0.01 && $0.bounds.intersects(menuBarStrip)
            }
            guard !menuBarShown else { continue }
            let belowNotch = CGRect(x: display.minX, y: display.minY + screen.safeAreaTop,
                                    width: display.width, height: display.height - screen.safeAreaTop)
            if candidates.contains(where: { matches($0.bounds, belowNotch, tolerance) }) {
                result.insert(screen.id)
            }
        }
        return result
    }

    static func matches(_ a: CGRect, _ b: CGRect, _ tolerance: CGFloat) -> Bool {
        abs(a.minX - b.minX) <= tolerance && abs(a.minY - b.minY) <= tolerance
            && abs(a.width - b.width) <= tolerance && abs(a.height - b.height) <= tolerance
    }
}
