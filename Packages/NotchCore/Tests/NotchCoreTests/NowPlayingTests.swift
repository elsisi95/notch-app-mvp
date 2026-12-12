import XCTest
@testable import NotchCore

final class NowPlayingTests: XCTestCase {
    let sep = String(NowPlayingParser.separator)

    func testParseMusicScriptOutput() {
        let raw = ["playing", "Song", "Artist", "Album", "245,5"].joined(separator: sep)
        let np = NowPlayingParser.parseScriptOutput(raw, player: .appleMusic)
        XCTAssertEqual(np.state, .playing)
        XCTAssertEqual(np.title, "Song")
        XCTAssertEqual(np.artist, "Artist")
        XCTAssertEqual(np.album, "Album")
        XCTAssertEqual(np.duration ?? 0, 245.5, accuracy: 0.001)
        XCTAssertNil(np.artworkURL)
    }

    func testParseSpotifyScriptOutput() {
        let raw = ["paused", "Track", "Band", "LP", "201000", "https://i.scdn.co/image/abc"].joined(separator: sep)
        let np = NowPlayingParser.parseScriptOutput(raw, player: .spotify)
        XCTAssertEqual(np.state, .paused)
        XCTAssertEqual(np.duration ?? 0, 201, accuracy: 0.001)
        XCTAssertEqual(np.artworkURL?.absoluteString, "https://i.scdn.co/image/abc")
    }

    func testInsecureArtworkURLIsIgnored() {
        let raw = ["playing", "T", "A", "B", "1000", "http://example.com/a.jpg"].joined(separator: sep)
        XCTAssertNil(NowPlayingParser.parseScriptOutput(raw, player: .spotify).artworkURL)
    }

    func testStoppedAndGarbage() {
        XCTAssertEqual(NowPlayingParser.parseScriptOutput("stopped", player: .appleMusic).state, .stopped)
        XCTAssertEqual(NowPlayingParser.parseScriptOutput("", player: .spotify).state, .stopped)
        XCTAssertEqual(NowPlayingParser.parseScriptOutput("playing", player: .spotify).state, .stopped)
    }

    func testFastForwardingCountsAsPlaying() {
        let raw = ["fast forwarding", "T", "A", "B", "10"].joined(separator: sep)
        XCTAssertEqual(NowPlayingParser.parseScriptOutput(raw, player: .appleMusic).state, .playing)
    }

    func testParseNotifications() {
        let music: [AnyHashable: Any] = ["Player State": "Playing", "Name": "N", "Artist": "A", "Album": "B",
                                         "Total Time": NSNumber(value: 180000)]
        let np = NowPlayingParser.parseNotification(music, player: .appleMusic)
        XCTAssertEqual(np.state, .playing)
        XCTAssertEqual(np.title, "N")
        XCTAssertEqual(np.duration ?? 0, 180, accuracy: 0.001)

        let spotify: [AnyHashable: Any] = ["Player State": "Paused", "Name": "S", "Duration": NSNumber(value: 1000)]
        XCTAssertEqual(NowPlayingParser.parseNotification(spotify, player: .spotify).state, .paused)
        XCTAssertEqual(NowPlayingParser.parseNotification(["Player State": "Stopped"], player: .spotify).state, .stopped)
    }

    func testSelectorPrefersPlaying() {
        let music = NowPlaying(player: .appleMusic, state: .paused, title: "m")
        let spotify = NowPlaying(player: .spotify, state: .playing, title: "s")
        let picked = PlayerSelector.select([.appleMusic: music, .spotify: spotify],
                                           lastChanged: [.appleMusic: 10, .spotify: 5])
        XCTAssertEqual(picked?.player, .spotify)
    }

    func testSelectorUsesRecencyWhenBothPaused() {
        let music = NowPlaying(player: .appleMusic, state: .paused, title: "m")
        let spotify = NowPlaying(player: .spotify, state: .paused, title: "s")
        let picked = PlayerSelector.select([.appleMusic: music, .spotify: spotify],
                                           lastChanged: [.appleMusic: 10, .spotify: 5])
        XCTAssertEqual(picked?.player, .appleMusic)
        XCTAssertNil(PlayerSelector.select([.spotify: NowPlaying(player: .spotify, state: .stopped)], lastChanged: [:]))
    }

    func testAutomationStatusMapping() {
        XCTAssertEqual(AutomationStatus.from(errorNumber: -1743), .denied)
        XCTAssertEqual(AutomationStatus.from(errorNumber: -600), .playerNotRunning)
        XCTAssertEqual(AutomationStatus.from(errorNumber: -50), .failed(code: -50))
    }

    func testScriptsTargetBundleIDsAndNeverLaunchByName() {
        for player in PlayerKind.allCases {
            let status = PlayerScripts.status(for: player)
            XCTAssertTrue(status.contains("application id \"\(player.bundleIdentifier)\""))
            for command in PlayerCommand.allCases {
                XCTAssertTrue(PlayerScripts.command(command, for: player).hasSuffix(command.scriptVerb))
            }
        }
        XCTAssertTrue(PlayerScripts.status(for: .spotify).contains("artwork url"))
        XCTAssertFalse(PlayerScripts.status(for: .appleMusic).contains("artwork url"))
    }

    func testTrackKeyChangesWithTrack() {
        let a = NowPlaying(player: .spotify, state: .playing, title: "1", artist: "x")
        var b = a
        b.state = .paused
        XCTAssertEqual(a.trackKey, b.trackKey)
        b.title = "2"
        XCTAssertNotEqual(a.trackKey, b.trackKey)
    }
}
