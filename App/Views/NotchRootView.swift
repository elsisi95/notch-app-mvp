import AppKit
import SwiftUI
import UniformTypeIdentifiers
import NotchCore

struct NotchRootView: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var media: MediaController
    @ObservedObject var shelf: ShelfController

    private var size: CGSize { model.isOpen ? model.expandedSize : model.collapsedSize }
    private var cornerRadius: CGFloat { model.isOpen ? 24 : (model.hasNotch ? 10 : 3) }

    var body: some View {
        ZStack(alignment: .top) {
            PanelShape(radius: cornerRadius)
                .fill(Color.black.opacity(model.isOpen || model.hasNotch ? 1 : 0.75))
                .overlay(
                    PanelShape(radius: cornerRadius)
                        .stroke(Color.accentColor.opacity(model.isDropTargeted ? 0.9 : 0), lineWidth: 2)
                )
                .frame(width: size.width, height: size.height)
                .contentShape(PanelShape(radius: cornerRadius))
                .onTapGesture {
                    if !model.isOpen { model.onClick?() }
                }

            if model.isOpen {
                expandedContent
                    .frame(width: model.expandedSize.width, height: model.expandedSize.height, alignment: .top)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onDrop(of: [UTType.fileURL], isTargeted: $model.isDropTargeted) { providers in
            shelf.add(providers: providers)
            return true
        }
        .onChange(of: model.isDropTargeted) { _, targeted in
            if targeted { model.onDragEntered?() }
        }
        .contextMenu {
            Button("Settings…") { model.onOpenSettings?() }
            Button("Quit Lintel") { NSApp.terminate(nil) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(model.isOpen ? "panel-expanded" : "panel-collapsed")
    }

    private var expandedContent: some View {
        HStack(alignment: .top, spacing: 14) {
            MediaView(media: media)
                .frame(width: 230)
            Divider()
                .overlay(Color.white.opacity(0.15))
            ShelfView(shelf: shelf)
        }
        .padding(.top, model.collapsedSize.height + 8)
        .padding(.horizontal, 18)
        .padding(.bottom, 14)
        .environment(\.colorScheme, .dark)
    }
}

/// Flat top edge that meets the screen edge, rounded bottom corners.
struct PanelShape: Shape {
    var radius: CGFloat

    var animatableData: CGFloat {
        get { radius }
        set { radius = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let r = min(radius, rect.height / 2, rect.width / 2)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
