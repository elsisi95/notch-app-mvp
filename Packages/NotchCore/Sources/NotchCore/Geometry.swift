import Foundation
import CoreGraphics

/// Plain description of a display, decoupled from NSScreen so it can be unit tested.
/// Frames use AppKit global coordinates (origin at the bottom-left of the primary display).
public struct ScreenInfo: Equatable, Hashable {
    public var id: UInt32
    public var frame: CGRect
    public var safeAreaTop: CGFloat
    public var auxiliaryTopLeft: CGRect?
    public var auxiliaryTopRight: CGRect?
    public var isBuiltIn: Bool

    public init(id: UInt32, frame: CGRect, safeAreaTop: CGFloat = 0,
                auxiliaryTopLeft: CGRect? = nil, auxiliaryTopRight: CGRect? = nil,
                isBuiltIn: Bool = false) {
        self.id = id
        self.frame = frame
        self.safeAreaTop = safeAreaTop
        self.auxiliaryTopLeft = auxiliaryTopLeft
        self.auxiliaryTopRight = auxiliaryTopRight
        self.isBuiltIn = isBuiltIn
    }

    public var hasNotch: Bool {
        guard safeAreaTop > 0, let left = auxiliaryTopLeft, let right = auxiliaryTopRight else { return false }
        return right.minX - left.maxX > 0
    }
}

public enum NotchGeometry {
    /// Collapsed size used on displays without a notch: a thin lip at the top edge, so it
    /// never hides menu bar items. The pointer stops at the screen edge, so it is easy to hit.
    public static let pillSize = CGSize(width: 200, height: 6)
    /// Expanded content size below the notch.
    public static let expandedContentSize = CGSize(width: 580, height: 132)
    public static let screenMargin: CGFloat = 8

    /// The collapsed hit area: the hardware notch, or a pill at the top centre.
    public static func collapsedRect(for screen: ScreenInfo) -> CGRect {
        if screen.hasNotch, let left = screen.auxiliaryTopLeft, let right = screen.auxiliaryTopRight {
            let height = screen.safeAreaTop
            return CGRect(x: left.maxX, y: screen.frame.maxY - height,
                          width: right.minX - left.maxX, height: height)
        }
        return CGRect(x: screen.frame.midX - pillSize.width / 2,
                      y: screen.frame.maxY - pillSize.height,
                      width: pillSize.width, height: pillSize.height)
    }

    /// The expanded panel: centred on the notch, hanging from the top edge, kept on screen.
    public static func expandedRect(for screen: ScreenInfo,
                                    contentSize: CGSize = expandedContentSize) -> CGRect {
        let collapsed = collapsedRect(for: screen)
        let maxWidth = max(collapsed.width, screen.frame.width - 2 * screenMargin)
        let width = min(max(contentSize.width, collapsed.width), maxWidth)
        let height = min(contentSize.height + collapsed.height, screen.frame.height / 2)
        var x = collapsed.midX - width / 2
        x = max(screen.frame.minX + screenMargin, min(x, screen.frame.maxX - screenMargin - width))
        if width >= screen.frame.width - 2 * screenMargin { x = screen.frame.midX - width / 2 }
        return CGRect(x: x, y: screen.frame.maxY - height, width: width, height: height)
    }
}
