import Foundation
import CoreGraphics

public enum DisplayMode: String, Codable, CaseIterable {
    case builtInOnly
    case allDisplays
    case pointerDisplay

    public var title: String {
        switch self {
        case .builtInOnly: return "Built-in display"
        case .allDisplays: return "All displays"
        case .pointerDisplay: return "Display with the pointer"
        }
    }
}

public enum DisplayPolicy {
    /// Which displays get a panel. Full-screen hiding is handled per window by the system,
    /// so it is not part of this decision.
    public static func displaysToShow(screens: [ScreenInfo],
                                      mode: DisplayMode,
                                      pointer: CGPoint?,
                                      showOnDisplaysWithoutNotch: Bool) -> [UInt32] {
        guard !screens.isEmpty else { return [] }
        let candidates: [ScreenInfo]
        switch mode {
        case .allDisplays:
            candidates = screens
        case .builtInOnly:
            if let builtIn = screens.first(where: { $0.isBuiltIn }) {
                candidates = [builtIn]
            } else {
                candidates = [screens[0]]
            }
        case .pointerDisplay:
            if let pointer, let match = screens.first(where: { contains($0.frame, pointer) }) {
                candidates = [match]
            } else {
                candidates = [screens[0]]
            }
        }
        let filtered = showOnDisplaysWithoutNotch ? candidates : candidates.filter { $0.hasNotch }
        return filtered.map(\.id)
    }

    /// Like CGRect.contains, but includes the top and right edges, where the pointer rests
    /// when pushed against the top of a display.
    static func contains(_ rect: CGRect, _ point: CGPoint) -> Bool {
        point.x >= rect.minX && point.x <= rect.maxX && point.y >= rect.minY && point.y <= rect.maxY
    }

    /// The screen under the pointer, or nil.
    public static func screen(containing point: CGPoint, in screens: [ScreenInfo]) -> UInt32? {
        screens.first(where: { contains($0.frame, point) })?.id
    }
}
