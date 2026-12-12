import AppKit
import SwiftUI
import NotchCore

struct ShelfView: View {
    @ObservedObject var shelf: ShelfController

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Shelf")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                if !shelf.entries.isEmpty {
                    Text("\(shelf.entries.count)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.4))
                        .accessibilityIdentifier("shelf-count")
                }
                Spacer()
                if !shelf.entries.isEmpty {
                    Button {
                        shelf.clear()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                    .help("Clear the shelf")
                    .accessibilityLabel("Clear the shelf")
                    .accessibilityIdentifier("shelf-clear")
                }
            }
            if shelf.entries.isEmpty {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                    .overlay(
                        Label("Drop files here", systemImage: "tray.and.arrow.down")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.6))
                    )
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("shelf-empty")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(shelf.entries) { entry in
                            ShelfTile(entry: entry, shelf: shelf)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .accessibilityIdentifier("shelf-items")
            }
        }
        .onAppear { shelf.refresh() }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct ShelfTile: View {
    let entry: ShelfController.Entry
    let shelf: ShelfController

    var body: some View {
        VStack(spacing: 4) {
            Image(nsImage: shelf.icon(for: entry))
                .resizable()
                .frame(width: 40, height: 40)
            Text(entry.item.displayName)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(entry.url == nil ? 0.4 : 0.85))
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(width: 68)
        }
        .opacity(entry.url == nil ? 0.5 : 1)
        .help(entry.url == nil ? "\(entry.item.displayName) (missing)" : entry.item.displayName)
        .onDrag { shelf.itemProvider(for: entry) }
        .onTapGesture(count: 2) { shelf.open(entry) }
        .contextMenu {
            Button("Open") { shelf.open(entry) }.disabled(entry.url == nil)
            Button("Show in Finder") { shelf.reveal(entry) }.disabled(entry.url == nil)
            Divider()
            Button("Remove from Shelf") { shelf.remove(entry.id) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(entry.item.displayName)
        .accessibilityIdentifier("shelf-item")
    }
}
