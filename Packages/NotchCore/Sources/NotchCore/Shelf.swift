import Foundation

public struct ShelfItem: Codable, Equatable, Identifiable {
    public var id: UUID
    public var displayName: String
    /// Security-scoped bookmark data (app scope).
    public var bookmark: Data
    /// Path at the time the item was added, used to avoid duplicates.
    public var originalPath: String
    public var addedAt: Date

    public init(id: UUID = UUID(), displayName: String, bookmark: Data, originalPath: String, addedAt: Date = Date()) {
        self.id = id
        self.displayName = displayName
        self.bookmark = bookmark
        self.originalPath = originalPath
        self.addedAt = addedAt
    }
}

public enum ShelfAddResult: Equatable {
    case added
    case duplicate
    /// The shelf was full; the oldest item was dropped to make room.
    case addedDroppingOldest(UUID)
}

/// Ordered list of shelf items, newest first.
public struct Shelf: Codable, Equatable {
    public static let defaultLimit = 30

    public private(set) var items: [ShelfItem]
    public var limit: Int {
        didSet { limit = max(1, limit); trimToLimit() }
    }

    public init(items: [ShelfItem] = [], limit: Int = Shelf.defaultLimit) {
        self.items = items
        self.limit = max(1, limit)
        trimToLimit()
    }

    @discardableResult
    public mutating func add(_ item: ShelfItem) -> ShelfAddResult {
        if items.contains(where: { $0.originalPath == item.originalPath }) {
            return .duplicate
        }
        items.insert(item, at: 0)
        if items.count > limit, let dropped = items.popLast() {
            return .addedDroppingOldest(dropped.id)
        }
        return .added
    }

    public mutating func remove(id: UUID) {
        items.removeAll { $0.id == id }
    }

    public mutating func removeAll() {
        items.removeAll()
    }

    public mutating func updateBookmark(id: UUID, bookmark: Data) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].bookmark = bookmark
    }

    private mutating func trimToLimit() {
        if items.count > limit { items = Array(items.prefix(limit)) }
    }
}

public protocol KeyValueStore: AnyObject {
    func data(forKey key: String) -> Data?
    func set(_ value: Any?, forKey key: String)
}

extension UserDefaults: KeyValueStore {}

public final class ShelfStore {
    public static let key = "shelf.v1"
    private let store: KeyValueStore

    public init(store: KeyValueStore) {
        self.store = store
    }

    public func load(limit: Int) -> Shelf {
        guard let data = store.data(forKey: Self.key),
              let shelf = try? JSONDecoder().decode(Shelf.self, from: data) else {
            return Shelf(limit: limit)
        }
        var result = shelf
        result.limit = limit
        return result
    }

    public func save(_ shelf: Shelf) {
        let data = try? JSONEncoder().encode(shelf)
        store.set(data, forKey: Self.key)
    }
}
