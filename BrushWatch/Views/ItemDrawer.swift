import SwiftUI

struct DrawerEntry: Identifiable {
    var id: String { item.id }
    let item: Item
    /// Small label in the corner, e.g. "x3" or "ON".
    var badge: String?
    var highlighted = false
}

/// A bottom drawer of items to drag into the scene. Paged instead of scrolling so dragging an item
/// never fights a scroll gesture. Drag positions are reported in the "home" coordinate space.
struct ItemDrawer: View {
    let title: String
    var tabs: [ItemCategory] = []
    @Binding var tab: ItemCategory
    let entries: [DrawerEntry]
    var emptyText: String
    var footer: String?
    let onClose: () -> Void
    let onTap: (Item) -> Void
    let onDrag: (Item, CGPoint) -> Void
    let onDrop: (Item, CGPoint) -> Void

    @State private var page = 0
    private let columns = 5, rows = 2
    private var perPage: Int { columns * rows }
    private var pageCount: Int { max(1, Int(ceil(Double(entries.count) / Double(perPage)))) }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(title).font(.pixel(18))
                if let footer { Text(footer).font(.pixel(12)).opacity(0.7) }
                Spacer()
                Button(action: onClose) { Image(systemName: "xmark").font(.pixel(16)).padding(8).pixelPanel() }
                    .buttonStyle(.plain)
            }

            if !tabs.isEmpty {
                HStack(spacing: 6) {
                    ForEach(tabs) { t in
                        Button { tab = t } label: {
                            Text(t.title).font(.pixel(11)).lineLimit(1).minimumScaleFactor(0.7)
                                .frame(maxWidth: .infinity).padding(.vertical, 6)
                                .pixelPanel(t == tab ? .accent : .paper)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if entries.isEmpty {
                Text(emptyText).font(.pixel(14)).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 150)
            } else {
                HStack(spacing: 6) {
                    pageButton("chevron.left", enabled: page > 0) { page -= 1 }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: columns), spacing: 8) {
                        ForEach(entries.dropFirst(page * perPage).prefix(perPage)) { cell($0) }
                        // Keep the grid height steady on a short last page.
                        ForEach(0..<max(0, perPage - pageSlice.count), id: \.self) { _ in Color.clear.frame(height: 66) }
                    }
                    pageButton("chevron.right", enabled: page < pageCount - 1) { page += 1 }
                }
            }
        }
        .padding(12)
        .pixelPanel()
        .onChange(of: tab) { page = 0 }
        .onChange(of: entries.count) { page = min(page, pageCount - 1) }
    }

    private var pageSlice: ArraySlice<DrawerEntry> { entries.dropFirst(page * perPage).prefix(perPage) }

    private func pageButton(_ icon: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.pixel(16)).frame(width: 22, height: 66) }
            .buttonStyle(.plain)
            .opacity(enabled ? 1 : 0.2)
            .disabled(!enabled)
    }

    private func cell(_ e: DrawerEntry) -> some View {
        VStack(spacing: 2) {
            ItemIcon(item: e.item, size: 38)
            Text(e.item.name).font(.pixel(8)).lineLimit(1).minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, minHeight: 66)
        .background(e.highlighted ? Color.accent : e.item.rarity == .common ? Color.white.opacity(0.6) : e.item.rarity.color.opacity(0.45))
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        .overlay(alignment: .topTrailing) {
            if let b = e.badge { Text(b).font(.pixel(9)).padding(.horizontal, 3).background(Color.ink).foregroundStyle(.white) }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap(e.item) }
        .gesture(
            DragGesture(minimumDistance: 4, coordinateSpace: .named(HomeView.space))
                .onChanged { onDrag(e.item, $0.location) }
                .onEnded { onDrop(e.item, $0.location) }
        )
    }
}

extension View {
    /// Reports this view's frame in a named coordinate space whenever it changes.
    func readFrame(in space: String, _ set: @escaping (CGRect) -> Void) -> some View {
        background(GeometryReader { g in
            let f = g.frame(in: .named(space))
            Color.clear.onAppear { set(f) }.onChange(of: f) { _, new in set(new) }
        })
    }
}
