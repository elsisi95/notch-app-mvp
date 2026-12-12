import AppKit
import NotchCore

/// File shelf backed by security-scoped bookmarks, so dropped files stay reachable across launches.
final class ShelfController: ObservableObject {
    struct Entry: Identifiable, Equatable {
        let item: ShelfItem
        let url: URL?
        var id: UUID { item.id }
    }

    @Published private(set) var entries: [Entry] = []

    private var shelf: Shelf
    private let store: ShelfStore
    private var accessing: [UUID: URL] = [:]

    init(store: ShelfStore, limit: Int) {
        self.store = store
        self.shelf = store.load(limit: limit)
        rebuildEntries()
    }

    deinit { stopAccessingAll() }

    // MARK: Adding

    func add(providers: [NSItemProvider]) {
        for provider in providers where provider.canLoadObject(ofClass: NSURL.self) {
            _ = provider.loadObject(ofClass: NSURL.self) { [weak self] object, _ in
                guard let url = (object as? NSURL).map({ $0 as URL }) else { return }
                // Make the bookmark straight away, while the drop's sandbox extension is fresh.
                let item = Self.makeItem(for: url)
                DispatchQueue.main.async { if let item { self?.insert(item) } }
            }
        }
    }

    @discardableResult
    func add(urls: [URL]) -> Int {
        var added = 0
        for url in urls {
            if let item = Self.makeItem(for: url), insert(item) { added += 1 }
        }
        return added
    }

    static func makeItem(for url: URL) -> ShelfItem? {
        guard url.isFileURL else { return nil }
        let didStart = url.startAccessingSecurityScopedResource()
        defer { if didStart { url.stopAccessingSecurityScopedResource() } }
        guard let bookmark = try? url.bookmarkData(options: [.withSecurityScope],
                                                   includingResourceValuesForKeys: nil, relativeTo: nil) else {
            return nil
        }
        return ShelfItem(displayName: FileManager.default.displayName(atPath: url.path),
                         bookmark: bookmark, originalPath: url.standardizedFileURL.path)
    }

    @discardableResult
    private func insert(_ item: ShelfItem) -> Bool {
        switch shelf.add(item) {
        case .duplicate:
            return false
        case .added:
            break
        case .addedDroppingOldest(let dropped):
            stopAccessing(dropped)
        }
        persistAndRebuild()
        return true
    }

    // MARK: Removing

    func remove(_ id: UUID) {
        stopAccessing(id)
        shelf.remove(id: id)
        persistAndRebuild()
    }

    func clear() {
        stopAccessingAll()
        shelf.removeAll()
        persistAndRebuild()
    }

    func setLimit(_ limit: Int) {
        guard limit != shelf.limit else { return }
        shelf.limit = limit
        let kept = Set(shelf.items.map(\.id))
        for id in accessing.keys where !kept.contains(id) { stopAccessing(id) }
        persistAndRebuild()
    }

    func stopAccessingAll() {
        accessing.values.forEach { $0.stopAccessingSecurityScopedResource() }
        accessing.removeAll()
    }

    private func stopAccessing(_ id: UUID) {
        accessing.removeValue(forKey: id)?.stopAccessingSecurityScopedResource()
    }

    // MARK: Using items

    func itemProvider(for entry: Entry) -> NSItemProvider {
        guard let url = entry.url else { return NSItemProvider() }
        return NSItemProvider(contentsOf: url) ?? NSItemProvider(object: url as NSURL)
    }

    func open(_ entry: Entry) {
        guard let url = entry.url else { return }
        NSWorkspace.shared.open(url)
    }

    func reveal(_ entry: Entry) {
        guard let url = entry.url else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func icon(for entry: Entry) -> NSImage {
        if let url = entry.url { return NSWorkspace.shared.icon(forFile: url.path) }
        return NSImage(systemSymbolName: "questionmark.folder", accessibilityDescription: nil) ?? NSImage()
    }

    // MARK: Persistence

    private func persistAndRebuild() {
        store.save(shelf)
        rebuildEntries()
    }

    private func rebuildEntries() {
        var refreshed = false
        let items = shelf.items
        entries = items.map { item in
            let (url, freshBookmark) = resolve(item)
            if let freshBookmark {
                shelf.updateBookmark(id: item.id, bookmark: freshBookmark)
                refreshed = true
            }
            return Entry(item: item, url: url)
        }
        if refreshed { store.save(shelf) }
    }

    /// Re-resolves every item, so files moved or renamed since the last look follow their new place.
    func refresh() {
        rebuildEntries()
    }

    private func resolve(_ item: ShelfItem) -> (URL?, Data?) {
        if let url = accessing[item.id] {
            if FileManager.default.fileExists(atPath: url.path) { return (url, nil) }
            // The file moved or was deleted: let the bookmark find it again.
            stopAccessing(item.id)
        }
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: item.bookmark, options: [.withSecurityScope],
                                 relativeTo: nil, bookmarkDataIsStale: &stale) else {
            return (nil, nil)
        }
        if url.startAccessingSecurityScopedResource() {
            accessing[item.id] = url
        }
        var fresh: Data?
        if stale {
            fresh = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
        }
        return (FileManager.default.fileExists(atPath: url.path) ? url : nil, fresh)
    }

    // MARK: UI test support

    func seedForUITests() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("ShelfDemo", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let names = ["Notes.txt", "Invoice.pdf", "Photo.png"]
        let urls = names.map { folder.appendingPathComponent($0) }
        for url in urls where !FileManager.default.fileExists(atPath: url.path) {
            try? Data("demo".utf8).write(to: url)
        }
        add(urls: urls)
    }
}
