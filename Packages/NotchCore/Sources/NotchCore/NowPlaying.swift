import Foundation

public enum PlayerKind: String, Codable, CaseIterable {
    case appleMusic
    case spotify

    public var bundleIdentifier: String {
        switch self {
        case .appleMusic: return "com.apple.Music"
        case .spotify: return "com.spotify.client"
        }
    }

    public var displayName: String {
        switch self {
        case .appleMusic: return "Music"
        case .spotify: return "Spotify"
        }
    }

    /// Distributed notification each player posts when its state changes.
    public var notificationName: String {
        switch self {
        case .appleMusic: return "com.apple.Music.playerInfo"
        case .spotify: return "com.spotify.client.PlaybackStateChanged"
        }
    }
}

public enum PlaybackState: String, Codable {
    case playing
    case paused
    case stopped

    init(raw: String) {
        switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "playing", "fast forwarding", "rewinding": self = .playing
        case "paused": self = .paused
        default: self = .stopped
        }
    }
}

public struct NowPlaying: Equatable {
    public var player: PlayerKind
    public var state: PlaybackState
    public var title: String
    public var artist: String
    public var album: String
    /// Seconds.
    public var duration: TimeInterval?
    public var artworkURL: URL?

    public init(player: PlayerKind, state: PlaybackState, title: String = "", artist: String = "",
                album: String = "", duration: TimeInterval? = nil, artworkURL: URL? = nil) {
        self.player = player
        self.state = state
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.artworkURL = artworkURL
    }

    /// Key that changes when the track changes; used to decide when to reload artwork.
    public var trackKey: String { "\(player.rawValue)|\(title)|\(artist)|\(album)" }
}

public enum NowPlayingParser {
    /// Field separator used by the status scripts (ASCII unit separator).
    public static let separator: Character = "\u{1F}"

    /// Parses the output of the status script:
    /// `state` alone when stopped, otherwise `state␟title␟artist␟album␟duration[␟artworkURL]`.
    public static func parseScriptOutput(_ raw: String, player: PlayerKind) -> NowPlaying {
        let fields = raw.split(separator: separator, omittingEmptySubsequences: false).map(String.init)
        let state = PlaybackState(raw: fields.first ?? "")
        guard fields.count >= 4, state != .stopped else {
            return NowPlaying(player: player, state: .stopped)
        }
        let duration = fields.count > 4 ? parseNumber(fields[4]) : nil
        let artwork = fields.count > 5 ? URL(string: fields[5].trimmingCharacters(in: .whitespaces)) : nil
        return NowPlaying(player: player, state: state,
                          title: fields[1], artist: fields[2], album: fields[3],
                          duration: normalizeDuration(duration, player: player),
                          artworkURL: artwork?.scheme == "https" ? artwork : nil)
    }

    /// Parses the userInfo of the player's distributed notification.
    public static func parseNotification(_ info: [AnyHashable: Any], player: PlayerKind) -> NowPlaying {
        let state = PlaybackState(raw: info["Player State"] as? String ?? "")
        guard state != .stopped else { return NowPlaying(player: player, state: .stopped) }
        let durationKey = player == .spotify ? "Duration" : "Total Time"
        var duration: TimeInterval?
        if let number = info[durationKey] as? NSNumber {
            duration = number.doubleValue
        } else if let string = info[durationKey] as? String {
            duration = parseNumber(string)
        }
        // Music reports Total Time in milliseconds in notifications; Spotify reports milliseconds too.
        if let value = duration { duration = value / 1000 }
        return NowPlaying(player: player, state: state,
                          title: info["Name"] as? String ?? "",
                          artist: info["Artist"] as? String ?? "",
                          album: info["Album"] as? String ?? "",
                          duration: duration)
    }

    /// Numbers from AppleScript may use a comma as the decimal separator.
    static func parseNumber(_ raw: String) -> Double? {
        Double(raw.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }

    /// Spotify's scripting interface reports duration in milliseconds, Music in seconds.
    static func normalizeDuration(_ value: Double?, player: PlayerKind) -> TimeInterval? {
        guard let value, value > 0 else { return nil }
        return player == .spotify ? value / 1000 : value
    }
}

public enum PlayerSelector {
    /// Picks what to show: a playing player wins; if both play, the most recently changed one;
    /// if none plays, the most recently changed paused one.
    public static func select(_ candidates: [PlayerKind: NowPlaying],
                              lastChanged: [PlayerKind: TimeInterval]) -> NowPlaying? {
        func recency(_ item: NowPlaying) -> TimeInterval { lastChanged[item.player] ?? -1 }
        let active = candidates.values.filter { $0.state != .stopped }
        let playing = active.filter { $0.state == .playing }
        if let best = playing.max(by: { recency($0) < recency($1) }) { return best }
        return active.max(by: { recency($0) < recency($1) })
    }
}

public enum PlayerCommand: String, CaseIterable {
    case playPause
    case nextTrack
    case previousTrack

    public var scriptVerb: String {
        switch self {
        case .playPause: return "playpause"
        case .nextTrack: return "next track"
        case .previousTrack: return "previous track"
        }
    }
}

public enum AutomationStatus: Equatable {
    case unknown
    case allowed
    case denied
    case playerNotRunning
    case failed(code: Int)

    /// Maps an AppleScript / Apple Event error number to a status.
    public static func from(errorNumber: Int) -> AutomationStatus {
        switch errorNumber {
        case -1743: return .denied           // errAEEventNotPermitted
        case -1744: return .denied           // errAEEventWouldRequireUserConsent
        case -600, -609, -10810: return .playerNotRunning // procNotFound, connectionInvalid, launch failed
        default: return .failed(code: errorNumber)
        }
    }
}

public enum PlayerScripts {
    public static func status(for player: PlayerKind) -> String {
        let id = player.bundleIdentifier
        let artwork = player == .spotify ? " & sep & (artwork url of t)" : ""
        return """
        tell application id "\(id)"
            set sep to character id 31
            set s to (player state as string)
            if s is "stopped" then return s
            try
                set t to current track
                return s & sep & (name of t) & sep & (artist of t) & sep & (album of t) & sep & ((duration of t) as string)\(artwork)
            on error
                return s & sep & "" & sep & "" & sep & ""
            end try
        end tell
        """
    }

    public static func command(_ command: PlayerCommand, for player: PlayerKind) -> String {
        "tell application id \"\(player.bundleIdentifier)\" to \(command.scriptVerb)"
    }

    /// Music only: returns the raw data of the current track's first artwork.
    public static let musicArtwork = """
    tell application id "com.apple.Music"
        try
            return raw data of artwork 1 of current track
        on error
            return ""
        end try
    end tell
    """
}
