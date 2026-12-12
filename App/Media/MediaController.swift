import AppKit
import NotchCore

/// Now-playing state for Music and Spotify. Updates come from the players' own change
/// notifications, so nothing is polled while idle. Apple Events are only sent to a player
/// that is already running, so the app never launches a player by itself.
final class MediaController: ObservableObject {
    @Published private(set) var nowPlaying: NowPlaying?
    @Published private(set) var artwork: NSImage?
    @Published private(set) var automation: [PlayerKind: AutomationStatus] = [:]

    private var candidates: [PlayerKind: NowPlaying] = [:]
    private var lastChanged: [PlayerKind: TimeInterval] = [:]
    private var enabled: Set<PlayerKind> = []
    private var observers: [NSObjectProtocol] = []
    private var workspaceObservers: [NSObjectProtocol] = []
    private var artworkKey: String?
    private var artworkTask: URLSessionDataTask?
    private var hasRefreshedOnce = false
    private var isDemo = false
    private let runner = ScriptRunner()

    deinit {
        observers.forEach { DistributedNotificationCenter.default().removeObserver($0) }
        workspaceObservers.forEach { NSWorkspace.shared.notificationCenter.removeObserver($0) }
    }

    /// The player whose Automation permission was denied, if it is the one we'd show.
    var blockedPlayer: PlayerKind? {
        let denied = enabled.filter { automation[$0] == .denied }
        guard !denied.isEmpty else { return nil }
        if let current = nowPlaying?.player, denied.contains(current) { return current }
        return nowPlaying == nil ? denied.sorted { $0.rawValue < $1.rawValue }.first : nil
    }

    func start(enabledPlayers: Set<PlayerKind>) {
        let center = NSWorkspace.shared.notificationCenter
        workspaceObservers.append(center.addObserver(forName: NSWorkspace.didTerminateApplicationNotification,
                                                     object: nil, queue: .main) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  let player = PlayerKind.allCases.first(where: { $0.bundleIdentifier == app.bundleIdentifier }) else { return }
            self?.update(NowPlaying(player: player, state: .stopped))
        })
        setEnabledPlayers(enabledPlayers)
    }

    func setEnabledPlayers(_ players: Set<PlayerKind>) {
        guard !isDemo else { return }
        enabled = players
        observers.forEach { DistributedNotificationCenter.default().removeObserver($0) }
        observers = players.map { player in
            DistributedNotificationCenter.default().addObserver(forName: Notification.Name(player.notificationName),
                                                                object: nil, queue: .main) { [weak self] note in
                self?.handleNotification(note, player: player)
            }
        }
        for player in PlayerKind.allCases where !players.contains(player) {
            candidates[player] = nil
        }
        reselect()
        if hasRefreshedOnce { refresh() }
    }

    /// First time the panel opens, ask running players for their state. Later updates come from notifications.
    func panelDidAppear() {
        guard !isDemo, !hasRefreshedOnce else { return }
        hasRefreshedOnce = true
        refresh()
    }

    func refresh() {
        for player in enabled where isRunning(player) {
            runner.run(PlayerScripts.status(for: player)) { [weak self] result in
                self?.handleStatus(result, player: player)
            }
        }
    }

    func send(_ command: PlayerCommand) {
        if isDemo {
            demoCommand(command)
            return
        }
        guard let player = nowPlaying?.player, isRunning(player) else { return }
        runner.run(PlayerScripts.command(command, for: player)) { [weak self] result in
            guard let self else { return }
            if let number = result.errorNumber {
                self.automation[player] = AutomationStatus.from(errorNumber: number)
            } else {
                self.automation[player] = .allowed
            }
        }
    }

    func openAutomationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Updates

    private func isRunning(_ player: PlayerKind) -> Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: player.bundleIdentifier).isEmpty
    }

    private func handleNotification(_ note: Notification, player: PlayerKind) {
        guard enabled.contains(player) else { return }
        var parsed = NowPlayingParser.parseNotification(note.userInfo ?? [:], player: player)
        if let previous = candidates[player], previous.trackKey == parsed.trackKey {
            parsed.artworkURL = previous.artworkURL
        }
        update(parsed)
        // Spotify's notification has no artwork link; fetch the full status once per track.
        if player == .spotify, parsed.state != .stopped, parsed.artworkURL == nil, isRunning(.spotify) {
            runner.run(PlayerScripts.status(for: .spotify)) { [weak self] result in
                self?.handleStatus(result, player: .spotify)
            }
        }
    }

    private func handleStatus(_ result: ScriptRunner.Result, player: PlayerKind) {
        if let number = result.errorNumber {
            automation[player] = AutomationStatus.from(errorNumber: number)
            objectWillChange.send()
            return
        }
        automation[player] = .allowed
        let raw = result.descriptor?.stringValue ?? ""
        update(NowPlayingParser.parseScriptOutput(raw, player: player))
    }

    private func update(_ item: NowPlaying) {
        if candidates[item.player] != item {
            candidates[item.player] = item
            lastChanged[item.player] = ProcessInfo.processInfo.systemUptime
        }
        reselect()
    }

    private func reselect() {
        let selected = PlayerSelector.select(candidates.filter { enabled.contains($0.key) }, lastChanged: lastChanged)
        if selected != nowPlaying { nowPlaying = selected }
        loadArtworkIfNeeded()
    }

    private func loadArtworkIfNeeded() {
        guard let now = nowPlaying else {
            artworkKey = nil
            artwork = nil
            return
        }
        let key = now.trackKey + "|" + (now.artworkURL?.absoluteString ?? "")
        guard key != artworkKey else { return }
        artworkKey = key
        artworkTask?.cancel()
        switch now.player {
        case .appleMusic:
            guard isRunning(.appleMusic) else { return }
            runner.run(PlayerScripts.musicArtwork) { [weak self] result in
                guard let self, self.artworkKey == key else { return }
                if let data = result.descriptor?.data, !data.isEmpty, let image = NSImage(data: data) {
                    self.artwork = image
                } else {
                    self.artwork = nil
                }
            }
        case .spotify:
            guard let url = now.artworkURL else {
                artwork = nil
                return
            }
            let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                let image = data.flatMap { NSImage(data: $0) }
                DispatchQueue.main.async {
                    guard let self, self.artworkKey == key else { return }
                    self.artwork = image
                }
            }
            artworkTask = task
            task.resume()
        }
    }

    // MARK: - Demo mode for UI tests and screenshots (no Apple Events)

    func startDemo(deniedPlayer: PlayerKind? = nil) {
        isDemo = true
        if let deniedPlayer {
            enabled = [deniedPlayer]
            automation[deniedPlayer] = .denied
            nowPlaying = nil
            return
        }
        enabled = [.appleMusic]
        nowPlaying = NowPlaying(player: .appleMusic, state: .playing, title: "Demo Song",
                                artist: "Demo Artist", album: "Demo Album", duration: 215)
        artwork = Self.demoArtwork()
    }

    private func demoCommand(_ command: PlayerCommand) {
        guard var now = nowPlaying else { return }
        switch command {
        case .playPause:
            now.state = now.state == .playing ? .paused : .playing
        case .nextTrack:
            now.title = "Next Demo Song"
        case .previousTrack:
            now.title = "Demo Song"
        }
        nowPlaying = now
    }

    private static func demoArtwork() -> NSImage {
        let size = NSSize(width: 128, height: 128)
        return NSImage(size: size, flipped: false) { rect in
            let gradient = NSGradient(colors: [.systemTeal, .systemIndigo])
            gradient?.draw(in: rect, angle: 45)
            return true
        }
    }
}
