import AppKit
import NotchCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) var state: AppState!
    private(set) var media: MediaController!
    private(set) var shelf: ShelfController!
    private var panels: PanelManager!
    private var statusItem: StatusItemController?
    private var settingsWindow: SettingsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let launch = LaunchOptions(arguments: ProcessInfo.processInfo.arguments,
                                   environment: ProcessInfo.processInfo.environment)
        // Unit tests use the app as host; don't put panels on screen for them.
        if launch.isHostingUnitTests { return }

        let defaults = launch.makeDefaults()
        ScreenReader.simulateNotch = launch.simulateNotch

        state = AppState(store: SettingsStore(store: defaults))
        if launch.showInFullScreen { state.settings.hideInFullScreen = false }
        media = MediaController()
        shelf = ShelfController(store: ShelfStore(store: defaults), limit: state.settings.shelfLimit)
        panels = PanelManager(settings: state.settings, media: media, shelf: shelf)
        panels.onOpenSettings = { [weak self] in self?.showSettings() }

        state.onChange = { [weak self] settings in
            guard let self else { return }
            self.media.setEnabledPlayers(settings.enabledPlayers)
            self.shelf.setLimit(settings.shelfLimit)
            self.panels.apply(settings: settings)
        }

        statusItem = StatusItemController(
            openPanel: { [weak self] in self?.panels.toggleMain() },
            openSettings: { [weak self] in self?.showSettings() })

        if launch.isUITest {
            media.startDemo(deniedPlayer: launch.deniedSpotify ? .spotify : nil)
            if launch.seedShelf { shelf.seedForUITests() }
        } else {
            media.start(enabledPlayers: state.settings.enabledPlayers)
        }
        panels.reload()

        if launch.openPanel { panels.openMain() }
        if launch.showSettings { showSettings() }
        if launch.fullScreenProbe { testSupport.openFullScreenProbe() }
        if launch.stress { testSupport.runStress(panels: panels, shelf: shelf) }
    }

    private let testSupport = UITestSupport()

    func applicationWillTerminate(_ notification: Notification) {
        shelf?.stopAccessingAll()
    }

    func showSettings() {
        if settingsWindow == nil {
            settingsWindow = SettingsWindowController(state: state, media: media, shelf: shelf)
        }
        settingsWindow?.present()
    }
}

extension AppSettings {
    var enabledPlayers: Set<PlayerKind> {
        var players = Set<PlayerKind>()
        if appleMusicEnabled { players.insert(.appleMusic) }
        if spotifyEnabled { players.insert(.spotify) }
        return players
    }
}

/// Launch arguments used by UI tests and screenshots.
struct LaunchOptions {
    let isUITest: Bool
    let openPanel: Bool
    let showSettings: Bool
    let seedShelf: Bool
    let simulateNotch: Bool
    let isHostingUnitTests: Bool
    let showInFullScreen: Bool
    let fullScreenProbe: Bool
    let deniedSpotify: Bool
    let stress: Bool

    init(arguments: [String], environment: [String: String]) {
        isUITest = arguments.contains("-UITest")
        openPanel = arguments.contains("-UITestOpenPanel")
        showSettings = arguments.contains("-UITestShowSettings")
        seedShelf = arguments.contains("-UITestSeedShelf")
        simulateNotch = arguments.contains("-SimulateNotch")
        showInFullScreen = arguments.contains("-UITestShowInFullScreen")
        fullScreenProbe = arguments.contains("-UITestFullScreenProbe")
        deniedSpotify = arguments.contains("-UITestDeniedSpotify")
        stress = arguments.contains("-UITestStress")
        isHostingUnitTests = environment["XCTestConfigurationFilePath"] != nil && !arguments.contains("-UITest")
    }

    func makeDefaults() -> UserDefaults {
        guard isUITest, let defaults = UserDefaults(suiteName: "uitest.defaults") else { return .standard }
        defaults.removePersistentDomain(forName: "uitest.defaults")
        return defaults
    }
}
