import Foundation

public enum OpenMode: String, Codable, CaseIterable {
    case hover
    case click

    public var title: String {
        switch self {
        case .hover: return "Hover"
        case .click: return "Click"
        }
    }
}

public enum HoverEffect: Equatable {
    case none
    case open
    case close
    /// Call `tick(at:)` after this many seconds.
    case scheduleCheck(after: TimeInterval)
}

/// Decides when the panel opens and closes. Times are monotonic seconds supplied by the caller,
/// so the logic can be tested without timers.
public struct HoverIntent: Equatable {
    public enum State: Equatable {
        case closed
        case pendingOpen(since: TimeInterval)
        case open
        case pendingClose(since: TimeInterval)
    }

    public private(set) var state: State = .closed
    public var mode: OpenMode
    public var openDelay: TimeInterval
    public var closeDelay: TimeInterval

    public init(mode: OpenMode = .hover, openDelay: TimeInterval = 0.15, closeDelay: TimeInterval = 0.3) {
        self.mode = mode
        self.openDelay = max(0, openDelay)
        self.closeDelay = max(0, closeDelay)
    }

    public var isOpen: Bool {
        switch state {
        case .open, .pendingClose: return true
        case .closed, .pendingOpen: return false
        }
    }

    public mutating func pointerEntered(at time: TimeInterval) -> HoverEffect {
        switch state {
        case .closed:
            guard mode == .hover else { return .none }
            if openDelay == 0 {
                state = .open
                return .open
            }
            state = .pendingOpen(since: time)
            return .scheduleCheck(after: openDelay)
        case .pendingClose:
            state = .open
            return .none
        case .pendingOpen, .open:
            return .none
        }
    }

    public mutating func pointerExited(at time: TimeInterval) -> HoverEffect {
        switch state {
        case .pendingOpen:
            state = .closed
            return .none
        case .open:
            if closeDelay == 0 {
                state = .closed
                return .close
            }
            state = .pendingClose(since: time)
            return .scheduleCheck(after: closeDelay)
        case .closed, .pendingClose:
            return .none
        }
    }

    public mutating func clicked(at time: TimeInterval) -> HoverEffect {
        switch state {
        case .closed, .pendingOpen:
            state = .open
            return .open
        case .open:
            state = .closed
            return .close
        case .pendingClose:
            state = .open
            return .none
        }
    }

    /// A file drag reached the notch: open at once so the shelf can take the drop.
    public mutating func dragEntered(at time: TimeInterval) -> HoverEffect {
        switch state {
        case .open:
            return .none
        case .pendingClose:
            state = .open
            return .none
        case .closed, .pendingOpen:
            state = .open
            return .open
        }
    }

    public mutating func tick(at time: TimeInterval) -> HoverEffect {
        let tolerance = 0.005
        switch state {
        case .pendingOpen(let since):
            let elapsed = time - since
            if elapsed + tolerance >= openDelay {
                state = .open
                return .open
            }
            return .scheduleCheck(after: openDelay - elapsed)
        case .pendingClose(let since):
            let elapsed = time - since
            if elapsed + tolerance >= closeDelay {
                state = .closed
                return .close
            }
            return .scheduleCheck(after: closeDelay - elapsed)
        case .closed, .open:
            return .none
        }
    }

    public mutating func forceClose() -> HoverEffect {
        let wasOpen = isOpen
        state = .closed
        return wasOpen ? .close : .none
    }
}
