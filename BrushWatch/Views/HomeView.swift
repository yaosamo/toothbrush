import SwiftUI

/// The pet's room: location background, the pet, poops to tap away, the gift box, and the main actions.
/// Feed and Dress open bottom drawers; items are dragged onto the pet (or, for places, into the scene).
struct HomeView: View {
    static let space = "home"

    @Environment(GameStore.self) private var store
    @State private var brushing = false
    @State private var giftOpen = false
    @State private var drawer: Drawer?
    @State private var dressTab: ItemCategory = .headgear
    @State private var speech: String?
    @State private var hop = false
    @State private var dragging: (item: Item, at: CGPoint)?
    @State private var petFrame: CGRect = .zero
    @State private var sceneFrame: CGRect = .zero

    enum Drawer { case feed, dress }

    var body: some View {
        // Redraw every second so mood follows the clock (poops turning into anger).
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let mood = store.mood(at: ctx.date)
            ZStack {
                background
                VStack(spacing: 12) {
                    topBar(mood: mood)
                    playArea(mood: mood)
                    bottom
                }
                .padding(.horizontal, 16).padding(.bottom, 8)

                if let dragging {
                    ItemIcon(item: dragging.item, size: 64)
                        .scaleEffect(overPet ? 1.25 : 1)
                        .position(dragging.at)
                        .allowsHitTesting(false)
                }
            }
            .coordinateSpace(name: Self.space)
        }
        .foregroundStyle(Color.ink)
        .animation(.spring(duration: 0.3), value: drawer)
        .task {
            while !Task.isCancelled {
                store.tick()
                try? await Task.sleep(for: .seconds(1))
            }
        }
        .onChange(of: store.state.poops.count) { old, new in
            if new > old { say("Oops… 💩"); UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        }
        .fullScreenCover(isPresented: $brushing) {
            BrushingView(plan: BrushingPlan(duration: store.rules.brushDuration)) { store.completeBrushing() }
        }
        .fullScreenCover(isPresented: $giftOpen) { GiftView() }
    }

    // MARK: Scene

    private var background: some View {
        let tint = store.equipped(.location)?.tint ?? Color(hex: "7CC86A")
        return ZStack(alignment: .bottom) {
            tint.opacity(0.55)
            Rectangle().fill(tint.opacity(0.9)).frame(height: 260)
                .overlay(alignment: .top) { Rectangle().fill(Color.ink).frame(height: 3) }
            // Placeholder: big location glyph until there's pixel art for each place.
            Text(store.equipped(.location)?.glyph ?? "").font(.system(size: 160)).opacity(0.25)
                .frame(maxHeight: .infinity, alignment: .center).offset(y: -160)
        }
        .ignoresSafeArea()
    }

    private var overPet: Bool {
        guard let d = dragging, d.item.category != .location else { return false }
        return petFrame.insetBy(dx: -24, dy: -24).contains(d.at)
    }

    private func playArea(mood: PetMood) -> some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                VStack(spacing: 10) {
                    Text(speech ?? mood.line).font(.pixel(14)).multilineTextAlignment(.center)
                        .padding(10).pixelPanel()
                    PetView(mood: mood,
                            headgear: store.equipped(.headgear),
                            shirt: store.equipped(.shirt),
                            bottoms: store.equipped(.bottoms),
                            accessory: store.equipped(.accessory))
                        .frame(width: min(w * 0.5, h * 0.45))
                        .scaleEffect(overPet ? 1.1 : 1)
                        .animation(.spring(duration: 0.2), value: overPet)
                        .offset(y: hop ? -24 : 0)
                        .readFrame(in: Self.space) { petFrame = $0 }
                        .onTapGesture { bounce() }
                }
                .position(x: w / 2, y: h * 0.45)

                ForEach(store.state.poops) { p in
                    PoopView(angry: mood == .angry)
                        .frame(width: 60)
                        .padding(12)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring) { store.clean(p.id) }
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            if store.state.poops.isEmpty { say("Ahh, much better!") }
                        }
                        .position(x: p.x * w, y: p.y * h)
                        .transition(.scale.combined(with: .opacity))
                }

                if store.state.pendingGifts > 0 {
                    Button { giftOpen = true } label: {
                        GiftBoxView().frame(width: 74)
                            .overlay(alignment: .topTrailing) {
                                Text("\(store.state.pendingGifts)").font(.pixel(13)).padding(4).pixelPanel(.accent).offset(x: 8, y: -8)
                            }
                    }
                    .buttonStyle(.plain)
                    .phaseAnimator([0, -10]) { v, y in v.offset(y: y) } animation: { _ in .easeInOut(duration: 0.5) }
                    .position(x: w * 0.86, y: h * 0.12)
                }
            }
        }
        .readFrame(in: Self.space) { sceneFrame = $0 }
    }

    // MARK: HUD

    private func topBar(mood: PetMood) -> some View {
        HStack {
            Label("\(store.state.brushCount)", systemImage: "sparkles")
                .font(.pixel(16)).padding(.horizontal, 12).padding(.vertical, 8).pixelPanel()
            Spacer()
            #if DEBUG
            debugMenu
            #endif
            Text(mood.rawValue.uppercased()).font(.pixel(13))
                .padding(.horizontal, 10).padding(.vertical, 8)
                .pixelPanel(mood == .angry ? Color(hex: "F28A7A") : mood == .uneasy ? Color(hex: "F5D88A") : Color(hex: "9AF0B0"))
        }
    }

    @ViewBuilder
    private var bottom: some View {
        switch drawer {
        case .feed:
            ItemDrawer(title: "FOOD", tab: .constant(.food),
                       entries: store.pantry.map { DrawerEntry(item: $0.item, badge: "x\($0.count)") },
                       emptyText: "No food yet.\nBrush your teeth to earn gifts!",
                       footer: "drag to pet",
                       onClose: { drawer = nil },
                       onTap: { _ in say("Drag food to me! 😋") },
                       onDrag: { dragging = ($0, $1) },
                       onDrop: drop)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .dress:
            let items = store.catalog.items(in: dressTab)
            ItemDrawer(title: "DRESS", tabs: ItemCategory.slots, tab: $dressTab,
                       entries: items.filter(store.isUnlocked).map { item in
                           let on = store.equipped(item.category)?.id == item.id
                           return DrawerEntry(item: item, badge: on ? "ON" : nil, highlighted: on)
                       },
                       emptyText: "Nothing here yet.\nBrush to find more!",
                       footer: "\(items.filter(store.isUnlocked).count)/\(items.count)",
                       onClose: { drawer = nil },
                       onTap: tapWearable,
                       onDrag: { dragging = ($0, $1) },
                       onDrop: drop)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case nil:
            actions.transition(.opacity)
        }
    }

    private var actions: some View {
        VStack(spacing: 14) {
            Button { brushing = true } label: {
                Label("BRUSH TEETH", systemImage: "mouth").frame(maxWidth: .infinity)
            }
            .buttonStyle(PixelButtonStyle())
            HStack(spacing: 14) {
                Button { drawer = .feed } label: { Label("FEED", systemImage: "fork.knife").frame(maxWidth: .infinity) }
                    .buttonStyle(PixelButtonStyle(fill: Color(hex: "9AF0B0")))
                Button { drawer = .dress } label: { Label("DRESS", systemImage: "tshirt").frame(maxWidth: .infinity) }
                    .buttonStyle(PixelButtonStyle(fill: Color(hex: "C8B8FF")))
            }
        }
    }

    // MARK: Drag & drop

    private func drop(_ item: Item, at point: CGPoint) {
        let onPet = overPet
        dragging = nil
        switch item.category {
        case .food:
            guard onPet else { return }
            switch store.feed(item.id) {
            case .ate: say("Munch munch! \(item.glyph ?? "")"); bounce()
            case .angry: say("Hmph! Clean up first!")
            case .full: say("I'm full!")
            case .none: break
            }
        case .location:
            guard sceneFrame.contains(point) else { return }
            store.equip(item)
            say("Ooh, \(item.name)!")
        default:
            guard onPet else { return }
            store.equip(item)
            say("Looking good! \(item.glyph ?? "")")
            bounce()
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// Tap an item that's on to take it off; tapping anything else explains dragging.
    private func tapWearable(_ item: Item) {
        if store.equipped(item.category)?.id == item.id, item.category != .location {
            store.toggle(item)
        } else {
            say(item.category == .location ? "Drag it into the scene!" : "Drag it onto me!")
        }
    }

    #if DEBUG
    private var debugMenu: some View {
        Menu {
            Button("Finish brushing now") { store.completeBrushing() }
            Button("Add gift") { store.debugGiveGift() }
            Button("Drop poop") { store.debugDropPoop() }
            Button("Make poops old (angry)") { store.debugAgePoops() }
            Button("Reset game", role: .destructive) { store.reset() }
        } label: {
            Image(systemName: "ladybug").font(.pixel(16)).padding(8).pixelPanel()
        }
    }
    #endif

    // MARK: Reactions

    private func say(_ text: String) {
        speech = text
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            if speech == text { speech = nil }
        }
    }

    private func bounce() {
        withAnimation(.spring(duration: 0.2)) { hop = true }
        Task {
            try? await Task.sleep(for: .seconds(0.2))
            withAnimation(.spring(duration: 0.3)) { hop = false }
        }
    }
}
