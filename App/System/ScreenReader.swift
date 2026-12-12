import AppKit
import NotchCore

enum ScreenReader {
    /// Draws a notch-sized panel on the main display of Macs without one (screenshots and UI tests).
    static var simulateNotch = false

    static func displayID(of screen: NSScreen) -> UInt32 {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        return (screen.deviceDescription[key] as? NSNumber)?.uint32Value ?? 0
    }

    static func info(for screen: NSScreen, isFirst: Bool) -> ScreenInfo {
        let id = displayID(of: screen)
        var info = ScreenInfo(id: id,
                              frame: screen.frame,
                              safeAreaTop: screen.safeAreaInsets.top,
                              auxiliaryTopLeft: screen.auxiliaryTopLeftArea,
                              auxiliaryTopRight: screen.auxiliaryTopRightArea,
                              isBuiltIn: CGDisplayIsBuiltin(id) != 0)
        if simulateNotch && isFirst && !info.hasNotch {
            let frame = screen.frame
            let width: CGFloat = 190
            let height: CGFloat = 32
            let side = (frame.width - width) / 2
            info.safeAreaTop = height
            info.auxiliaryTopLeft = CGRect(x: frame.minX, y: frame.maxY - height, width: side, height: height)
            info.auxiliaryTopRight = CGRect(x: frame.maxX - side, y: frame.maxY - height, width: side, height: height)
        }
        return info
    }

    static func allScreens() -> [ScreenInfo] {
        NSScreen.screens.enumerated().map { index, screen in info(for: screen, isFirst: index == 0) }
    }
}
