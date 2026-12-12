import XCTest
@testable import NotchCore

final class MemoryStore: KeyValueStore {
    var values: [String: Any] = [:]
    func data(forKey key: String) -> Data? { values[key] as? Data }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
}

final class ShelfTests: XCTestCase {
    func item(_ path: String) -> ShelfItem {
        ShelfItem(displayName: (path as NSString).lastPathComponent, bookmark: Data(path.utf8), originalPath: path)
    }

    func testAddNewestFirstAndDedupe() {
        var shelf = Shelf()
        XCTAssertEqual(shelf.add(item("/a.txt")), .added)
        XCTAssertEqual(shelf.add(item("/b.txt")), .added)
        XCTAssertEqual(shelf.add(item("/a.txt")), .duplicate)
        XCTAssertEqual(shelf.items.map(\.originalPath), ["/b.txt", "/a.txt"])
    }

    func testLimitDropsOldest() {
        var shelf = Shelf(limit: 2)
        let first = item("/1")
        shelf.add(first)
        shelf.add(item("/2"))
        XCTAssertEqual(shelf.add(item("/3")), .addedDroppingOldest(first.id))
        XCTAssertEqual(shelf.items.map(\.originalPath), ["/3", "/2"])
    }

    func testLoweringLimitTrims() {
        var shelf = Shelf(limit: 5)
        (1...5).forEach { shelf.add(item("/\($0)")) }
        shelf.limit = 2
        XCTAssertEqual(shelf.items.count, 2)
        shelf.limit = 0
        XCTAssertEqual(shelf.limit, 1)
    }

    func testRemoveAndPersist() {
        let store = MemoryStore()
        let shelfStore = ShelfStore(store: store)
        var shelf = Shelf()
        let a = item("/a")
        shelf.add(a)
        shelf.add(item("/b"))
        shelf.remove(id: a.id)
        shelfStore.save(shelf)
        let loaded = shelfStore.load(limit: 30)
        XCTAssertEqual(loaded.items.map(\.originalPath), ["/b"])
    }

    func testCorruptDataLoadsEmpty() {
        let store = MemoryStore()
        store.set(Data("nope".utf8), forKey: ShelfStore.key)
        XCTAssertTrue(ShelfStore(store: store).load(limit: 30).items.isEmpty)
    }
}

final class SettingsTests: XCTestCase {
    func testDefaults() {
        let s = AppSettings()
        XCTAssertEqual(s.displayMode, .builtInOnly)
        XCTAssertTrue(s.hideInFullScreen)
        XCTAssertEqual(s.openMode, .hover)
        XCTAssertEqual(s.hoverDelay, 0.15, accuracy: 0.0001)
    }

    func testRoundTrip() {
        let store = MemoryStore()
        let settingsStore = SettingsStore(store: store)
        var s = AppSettings()
        s.displayMode = .pointerDisplay
        s.spotifyEnabled = false
        s.hoverDelayMilliseconds = 300
        settingsStore.save(s)
        XCTAssertEqual(settingsStore.load(), s)
    }

    func testMissingAndUnknownValuesFallBackToDefaults() throws {
        let json = #"{"displayMode":"somethingNew","spotifyEnabled":false,"hoverDelayMilliseconds":99999}"#
        let s = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
        XCTAssertEqual(s.displayMode, .builtInOnly)
        XCTAssertFalse(s.spotifyEnabled)
        XCTAssertEqual(s.hoverDelayMilliseconds, AppSettings.hoverDelayRange.upperBound)
        XCTAssertTrue(s.hideInFullScreen)
    }
}
