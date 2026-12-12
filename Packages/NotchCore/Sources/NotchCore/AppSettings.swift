import Foundation

public struct AppSettings: Codable, Equatable {
    public var displayMode: DisplayMode = .builtInOnly
    public var hideInFullScreen: Bool = true
    public var showOnDisplaysWithoutNotch: Bool = true
    public var openMode: OpenMode = .hover
    public var hoverDelayMilliseconds: Int = 150
    public var appleMusicEnabled: Bool = true
    public var spotifyEnabled: Bool = true
    public var shelfLimit: Int = Shelf.defaultLimit

    public static let hoverDelayRange = 0...600
    public static let shelfLimitRange = 5...100

    public init() {}

    public var hoverDelay: TimeInterval {
        TimeInterval(min(max(hoverDelayMilliseconds, Self.hoverDelayRange.lowerBound), Self.hoverDelayRange.upperBound)) / 1000
    }

    enum CodingKeys: String, CodingKey {
        case displayMode, hideInFullScreen, showOnDisplaysWithoutNotch, openMode
        case hoverDelayMilliseconds, appleMusicEnabled, spotifyEnabled, shelfLimit
    }

    /// Missing or unknown values fall back to defaults, so older or newer saved settings never fail to load.
    public init(from decoder: Decoder) throws {
        let defaults = AppSettings()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        displayMode = (try? c.decodeIfPresent(DisplayMode.self, forKey: .displayMode)) ?? defaults.displayMode
        hideInFullScreen = (try? c.decodeIfPresent(Bool.self, forKey: .hideInFullScreen)) ?? defaults.hideInFullScreen
        showOnDisplaysWithoutNotch = (try? c.decodeIfPresent(Bool.self, forKey: .showOnDisplaysWithoutNotch)) ?? defaults.showOnDisplaysWithoutNotch
        openMode = (try? c.decodeIfPresent(OpenMode.self, forKey: .openMode)) ?? defaults.openMode
        hoverDelayMilliseconds = (try? c.decodeIfPresent(Int.self, forKey: .hoverDelayMilliseconds)) ?? defaults.hoverDelayMilliseconds
        appleMusicEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .appleMusicEnabled)) ?? defaults.appleMusicEnabled
        spotifyEnabled = (try? c.decodeIfPresent(Bool.self, forKey: .spotifyEnabled)) ?? defaults.spotifyEnabled
        shelfLimit = (try? c.decodeIfPresent(Int.self, forKey: .shelfLimit)) ?? defaults.shelfLimit
        hoverDelayMilliseconds = min(max(hoverDelayMilliseconds, Self.hoverDelayRange.lowerBound), Self.hoverDelayRange.upperBound)
        shelfLimit = min(max(shelfLimit, Self.shelfLimitRange.lowerBound), Self.shelfLimitRange.upperBound)
    }
}

public final class SettingsStore {
    public static let key = "settings.v1"
    private let store: KeyValueStore

    public init(store: KeyValueStore) {
        self.store = store
    }

    public func load() -> AppSettings {
        guard let data = store.data(forKey: Self.key),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return AppSettings()
        }
        return settings
    }

    public func save(_ settings: AppSettings) {
        store.set(try? JSONEncoder().encode(settings), forKey: Self.key)
    }
}
