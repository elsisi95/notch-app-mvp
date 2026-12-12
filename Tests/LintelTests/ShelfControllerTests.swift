import XCTest
import NotchCore
@testable import Lintel

final class ShelfControllerTests: XCTestCase {
    var defaults: UserDefaults!
    var folder: URL!

    override func setUpWithError() throws {
        defaults = UserDefaults(suiteName: "tests.\(UUID().uuidString)")
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
    }

    private func makeFile(_ name: String) throws -> URL {
        let url = folder.appendingPathComponent(name)
        try Data("hello".utf8).write(to: url)
        return url
    }

    func testAddPersistsAndResolvesAcrossInstances() throws {
        let file = try makeFile("a.txt")
        let first = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        XCTAssertEqual(first.add(urls: [file]), 1)
        XCTAssertEqual(first.entries.first?.url?.lastPathComponent, "a.txt")
        first.stopAccessingAll()

        let second = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        XCTAssertEqual(second.entries.count, 1)
        XCTAssertEqual(second.entries.first?.url?.standardizedFileURL.path, file.standardizedFileURL.path)
    }

    func testDuplicateIsIgnored() throws {
        let file = try makeFile("b.txt")
        let shelf = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        XCTAssertEqual(shelf.add(urls: [file, file]), 1)
        XCTAssertEqual(shelf.entries.count, 1)
    }

    func testDeletedFileShowsAsMissing() throws {
        let file = try makeFile("c.txt")
        let shelf = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        shelf.add(urls: [file])
        shelf.stopAccessingAll()
        try FileManager.default.removeItem(at: file)
        let reloaded = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        XCTAssertEqual(reloaded.entries.count, 1)
        XCTAssertNil(reloaded.entries.first?.url)
    }

    func testRemoveClearAndLimit() throws {
        let files = try (1...4).map { try makeFile("\($0).txt") }
        let shelf = ShelfController(store: ShelfStore(store: defaults), limit: 3)
        shelf.add(urls: files)
        XCTAssertEqual(shelf.entries.count, 3)
        XCTAssertEqual(shelf.entries.first?.item.displayName, "4.txt")
        shelf.remove(shelf.entries[0].id)
        XCTAssertEqual(shelf.entries.count, 2)
        shelf.setLimit(1)
        XCTAssertEqual(shelf.entries.count, 1)
        shelf.clear()
        XCTAssertTrue(shelf.entries.isEmpty)
    }

    func testNonFileURLIsRejected() {
        XCTAssertNil(ShelfController.makeItem(for: URL(string: "https://example.com")!))
    }

    func testDragOutProviderHasFile() throws {
        let file = try makeFile("d.txt")
        let shelf = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        shelf.add(urls: [file])
        let provider = shelf.itemProvider(for: shelf.entries[0])
        XCTAssertTrue(provider.hasItemConformingToTypeIdentifier("public.file-url")
                      || provider.hasItemConformingToTypeIdentifier("public.plain-text")
                      || !provider.registeredTypeIdentifiers.isEmpty)
    }
}

final class AppStateTests: XCTestCase {
    func testSettingsChangesAreSavedAndReported() {
        let defaults = UserDefaults(suiteName: "tests.\(UUID().uuidString)")!
        let store = SettingsStore(store: defaults)
        let state = AppState(store: store)
        var reported: AppSettings?
        state.onChange = { reported = $0 }
        state.settings.displayMode = .allDisplays
        XCTAssertEqual(reported?.displayMode, .allDisplays)
        XCTAssertEqual(store.load().displayMode, .allDisplays)
    }

    func testCollectionBehaviorFollowsFullScreenSetting() {
        XCTAssertFalse(NotchPanel.collectionBehavior(hideInFullScreen: true).contains(.fullScreenAuxiliary))
        XCTAssertTrue(NotchPanel.collectionBehavior(hideInFullScreen: false).contains(.fullScreenAuxiliary))
        XCTAssertTrue(NotchPanel.collectionBehavior(hideInFullScreen: true).contains(.canJoinAllSpaces))
    }

    func testEnabledPlayers() {
        var settings = AppSettings()
        settings.spotifyEnabled = false
        XCTAssertEqual(settings.enabledPlayers, [.appleMusic])
    }
}

final class ShelfMoveTests: XCTestCase {
    func testMovedFileIsFoundAgainOnRefresh() throws {
        let defaults = UserDefaults(suiteName: "tests.\(UUID().uuidString)")!
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let original = folder.appendingPathComponent("move-me.txt")
        try Data("hello".utf8).write(to: original)

        let shelf = ShelfController(store: ShelfStore(store: defaults), limit: 10)
        XCTAssertEqual(shelf.add(urls: [original]), 1)
        let moved = folder.appendingPathComponent("moved.txt")
        try FileManager.default.moveItem(at: original, to: moved)

        shelf.refresh()
        XCTAssertEqual(shelf.entries.count, 1)
        XCTAssertEqual(shelf.entries.first?.url?.lastPathComponent, "moved.txt",
                       "the bookmark should follow a renamed file")
        shelf.stopAccessingAll()
    }
}
