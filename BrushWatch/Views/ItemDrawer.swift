import SwiftUI

/// The four bottom drawers.
enum DrawerKind: String, CaseIterable, Identifiable {
    case feed, dress, tricks, places
    var id: String { rawValue }

    var title: String {
        switch self {
        case .feed: "FEED"
        case .dress: "DRESS"
        case .tricks: "TRICKS"
        case .places: "PLACES"
        }
    }

    var color: Color {
        switch self {
        case .feed: Color(hex: "9AF0B0")
        case .dress: Color(hex: "C8B8FF")
        case .tricks: Color(hex: "9AD8F2")
        case .places: Color(hex: "F5D88A")
        }
    }

    /// One-line instruction next to the title.
    var hint: String {
        switch self {
        case .feed: "Drag food up to me"
        case .dress: "Drag on · drag off me to remove"
        case .tricks: "Tap a trick"
        case .places: "Tap a place"
        }
    }
}

struct DrawerEntry: Identifiable {
    var id: String { item.id }
    let item: Item
    /// Small label in the corner, e.g. "x3", "ON" or "HERE".
    var badge: String?
    var highlighted = false
    /// Not available: can't be used. Shown as a silhouette, unless it's `discovered`.
    var locked = false
    /// Had it before (e.g. food that's all eaten): shown in color, faded, with its name, instead of a silhouette.
    var discovered = false
    /// Drawn as an unknown silhouette ("???").
    var unknown: Bool { locked && !discovered }
}

/// A bottom tray of items. Scrolls sideways; pulling an item *up* lifts it out to drag it onto the pet.
/// Positions are reported in the home coordinate space.
struct ItemDrawer: View {
    let kind: DrawerKind
    var tabs: [ItemCategory] = []
    @Binding var tab: ItemCategory
    let entries: [DrawerEntry]
    let emptyText: String
    var counter: String?
    /// The item currently lifted out of this drawer (its tile dims, and the tray stops scrolling).
    var liftedID: String?
    let onClose: () -> Void
    let onTap: (Item) -> Void
    let onDrag: (Item, _ at: CGPoint, _ from: CGPoint) -> Void
    let onDrop: (Item, _ at: CGPoint, _ from: CGPoint) -> Void
    let onCancel: (Item) -> Void
    /// Tapping (or trying to drag) a locked item.
    var onLocked: (Item) -> Void = { _ in }

    static let tile = CGSize(width: 78, height: 92)

    var body: some View {
        VStack(spacing: 12) {
            header
            if !tabs.isEmpty { tabBar }
            content
                .frame(height: Self.tile.height * 2 + 10 + 4)
        }
        .padding(.top, 14)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            // Extends under the home indicator; a colored lip along the top edge.
            ZStack(alignment: .top) {
                Color.paper
                Rectangle().fill(kind.color).frame(height: 8)
                Rectangle().fill(Color.ink).frame(height: 3)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("drawer.\(kind.rawValue)")
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(kind.title).font(.pixel(22))
            if let counter { Text(counter).font(.pixel(13)).opacity(0.6) }
            Spacer(minLength: 4)
            Text(kind.hint).font(.pixel(11)).opacity(0.6).lineLimit(1).minimumScaleFactor(0.7)
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 14, weight: .black))
                    .frame(width: 34, height: 34).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("drawer.close")
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private var tabBar: some View {
        HStack(spacing: 8) {
            ForEach(tabs) { t in
                Button { withAnimation(.easeInOut(duration: 0.2)) { tab = t } } label: {
                    Text(t.title).font(.pixel(13)).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity).padding(.vertical, 7)
                        .pixelPanel(t == tab ? kind.color : .paper)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("tab.\(t.rawValue)")
            }
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var content: some View {
        if entries.isEmpty {
            Text(emptyText).font(.pixel(15)).multilineTextAlignment(.center).opacity(0.7)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .id(tab)
                .transition(.opacity)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: [GridItem(.fixed(Self.tile.height), spacing: 10),
                                 GridItem(.fixed(Self.tile.height))], spacing: 12) {
                    ForEach(entries) { e in
                        DrawerTile(entry: e, tint: kind.color, lifted: e.id == liftedID,
                                   onTap: { e.locked ? onLocked(e.item) : onTap(e.item) },
                                   onDrag: { onDrag(e.item, $0, $1) },
                                   onDrop: { onDrop(e.item, $0, $1) },
                                   onCancel: { onCancel(e.item) })
                    }
                }
                // Room for the tiles' offset shadows and corner badges.
                .padding(.leading, 16).padding(.trailing, 20).padding(.top, 6).padding(.bottom, 4)
            }
            .accessibilityIdentifier("drawer.scroll")
            .id(tab)
            .transition(.opacity)
        }
    }
}

/// One item in a drawer. Tap it, scroll past it sideways, or pull it up to drag it out.
struct DrawerTile: View {
    let entry: DrawerEntry
    let tint: Color
    let lifted: Bool
    let onTap: () -> Void
    let onDrag: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onDrop: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onCancel: () -> Void

    private enum Intent { case undecided, drag, scroll }
    @State private var intent = Intent.undecided
    @GestureState private var touching = false

    var body: some View {
        let item = entry.item
        VStack(spacing: 4) {
            ItemIcon(item: item, size: 48, silhouette: entry.unknown)
                .opacity(entry.locked && entry.discovered ? 0.4 : 1)
            Text(entry.unknown ? "???" : item.name).font(.pixel(11)).lineLimit(1).minimumScaleFactor(0.55)
                .opacity(entry.locked ? 0.6 : 1)
                .padding(.horizontal, 4)
        }
        .frame(width: ItemDrawer.tile.width, height: ItemDrawer.tile.height)
        .background(entry.highlighted ? tint : entry.locked ? Color(hex: "D8D4CC") : Color.white.opacity(0.85))
        .overlay(alignment: .bottom) {
            if item.rarity != .common { Rectangle().fill(item.rarity.color).frame(height: 5) }
        }
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2.5))
        .background(Rectangle().fill(Color.ink).offset(x: 3, y: 3))
        .overlay(alignment: .topTrailing) {
            if let b = entry.badge {
                Text(b).font(.pixel(11)).foregroundStyle(.white)
                    .padding(.horizontal, 4).padding(.vertical, 1)
                    .background(Rectangle().fill(Color.ink))
                    .offset(x: 4, y: -5)
            }
        }
        .opacity(lifted ? 0.3 : 1)
        .scaleEffect(touching && intent != .scroll ? 0.94 : 1)
        .animation(.spring(duration: 0.2), value: touching)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .modifier(liftOut)
        // If the system cancels the touch mid-drag, onEnded never fires: send the item home.
        .onChange(of: touching) { _, now in
            if !now, intent == .drag { intent = .undecided; onCancel() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tile.\(item.id)")
        .accessibilityValue(entry.unknown ? "unknown" : entry.locked ? "faded" : "")
    }

    /// Pulling a tile *up* lifts the item out; sideways swipes scroll the tray. On iOS 18+ a SwiftUI drag inside a
    /// ScrollView grabs every touch (the tray couldn't scroll), so there a UIKit pan that only starts on an upward
    /// pull does it; iOS 17 keeps the SwiftUI drag, which works there.
    private var liftOut: LiftOutModifier {
        LiftOutModifier(enabled: !entry.locked, onDrag: onDrag, onDrop: onDrop, onCancel: onCancel,
                        legacy: legacyDrag)
    }

    private var legacyDrag: AnyGesture<Void> {
        AnyGesture(
                DragGesture(minimumDistance: 6, coordinateSpace: .named(HomeView.space))
                    .updating($touching) { _, state, _ in state = true }
                    .onChanged { v in
                        switch intent {
                        case .undecided:
                            let dx = v.translation.width, dy = v.translation.height
                            // Mostly upward = lift the item out; anything else = let the tray scroll.
                            if dy < -6, abs(dy) > abs(dx) * 0.8 {
                                intent = .drag
                                onDrag(v.location, v.startLocation)
                            } else if abs(dx) > 6 || dy > 6 {
                                intent = .scroll
                            }
                        case .drag:
                            onDrag(v.location, v.startLocation)
                        case .scroll:
                            break
                        }
                    }
                    .onEnded { v in
                        if intent == .drag { onDrop(v.location, v.startLocation) }
                        intent = .undecided
                    }
            .map { _ in () }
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

/// Lifts an item out of the drawer by pulling it up (see `DrawerTile.liftOut`).
struct LiftOutModifier: ViewModifier {
    let enabled: Bool
    let onDrag: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onDrop: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onCancel: () -> Void
    let legacy: AnyGesture<Void>

    func body(content: Content) -> some View {
        if !enabled {
            content
        } else if #available(iOS 18, *) {
            content.gesture(UpwardPan(onDrag: onDrag, onDrop: onDrop, onCancel: onCancel))
        } else {
            content.simultaneousGesture(legacy)
        }
    }
}

/// A pan that only begins when the finger starts moving mostly upward; otherwise it fails at once and the
/// drawer's scroll view takes the touch.
@available(iOS 18, *)
struct UpwardPan: UIGestureRecognizerRepresentable {
    let onDrag: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onDrop: (_ at: CGPoint, _ from: CGPoint) -> Void
    let onCancel: () -> Void

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var start: CGPoint = .zero
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let pan = g as? UIPanGestureRecognizer else { return false }
            let v = pan.velocity(in: pan.view), t = pan.translation(in: pan.view)
            let dx = abs(t.x) + abs(v.x) * 0.02, dy = t.y + v.y * 0.02
            return dy < 0 && -dy > dx * 0.8
        }
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            false
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let at = context.converter.location(in: .named(HomeView.space))
        switch pan.state {
        case .began:
            // Where the finger first went down: back off by how far it moved before the pan began.
            let t = pan.translation(in: pan.view)
            context.coordinator.start = CGPoint(x: at.x - t.x, y: at.y - t.y)
            onDrag(at, context.coordinator.start)
        case .changed: onDrag(at, context.coordinator.start)
        case .ended: onDrop(at, context.coordinator.start)
        case .cancelled, .failed: onCancel()
        default: break
        }
    }
}
