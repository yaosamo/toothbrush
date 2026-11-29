import SwiftUI
import UIKit

/// The pet's room. The pet stands in the middle; poops, the dropped gift, effects and the dragged item
/// are drawn in one layer positioned in the "home" coordinate space around the pet's frame.
/// Feed, Dress and Tricks open bottom drawers; items are dragged onto the pet.
struct HomeView: View {
    static let space = "home"

    @Environment(GameStore.self) private var store
    @State private var brushing = false
    @State private var rewards: [Reward]?
    @State private var drawer: Drawer?
    @State private var dressTab: ItemCategory = .headgear
    @State private var speech: String?
    @State private var dragging: (item: Item, at: CGPoint)?
    @State private var petFrame: CGRect = .zero
    @State private var drawerFrame: CGRect = .zero
    @State private var pose = PetPose()
    @State private var cheering = false
    @State private var motionTask: Task<Void, Never>?
    @State private var bursts: [Burst] = []
    @State private var puffs: [Burst] = []

    enum Drawer { case feed, dress, tricks, places }

    struct Burst: Identifiable {
        let id = UUID()
        let glyph: String
        let at: CGPoint
    }

    /// Where the pet's feet stand, as a fraction of the full screen height. Background images are
    /// composed with their wall/floor line at `floorLine` (see README), so the pet stands on the floor.
    static let floorLine = 0.53, feetLine = 0.61

    var body: some View {
        GeometryReader { geo in
            let insets = geo.safeAreaInsets
            let fullHeight = geo.size.height + insets.top + insets.bottom
            let feetY = Self.feetLine * fullHeight - insets.top
            // Redraw every second so mood follows the clock (poops turning into anger).
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let mood = store.mood(at: ctx.date)
                ZStack {
                    background
                    pet(mood: mood, width: geo.size.width, feetY: feetY)
                    objects(mood: mood, bounds: CGRect(origin: .zero, size: geo.size))

                    VStack(spacing: 12) {
                        topBar(mood: mood)
                        Spacer()
                        bottom.readFrame(in: Self.space) { drawerFrame = $0 }
                    }
                    .padding(.horizontal, 16).padding(.bottom, 8)

                    if let dragging {
                        ItemIcon(item: dragging.item, size: 64)
                            .scaleEffect(overPet ? 1.25 : 1)
                            .position(dragging.at)
                            .allowsHitTesting(false)
                    }

                    if let rewards {
                        GiftOverlay(rewards: rewards) { withAnimation { self.rewards = nil } }
                            .transition(.opacity)
                    }
                }
                .coordinateSpace(name: Self.space)
            }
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
            if new > old { say(new - old > 1 ? "Oops… \(new - old) piles! 💩" : "Oops… 💩"); UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        }
        .fullScreenCover(isPresented: $brushing) {
            BrushingView(plan: BrushingPlan(duration: store.rules.brushDuration)) { store.completeBrushing() }
        }
    }

    // MARK: Scene

    @ViewBuilder
    private var background: some View {
        let loc = store.equipped(.location)
        if let name = loc?.sprite, UIImage(named: name) != nil {
            // Fills the screen height; the sides crop a little on narrow phones.
            GeometryReader { g in
                Image(name).interpolation(.none).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
        } else {
            // Placeholder for places without art yet: tinted wall and floor split at the same line.
            let tint = loc?.tint ?? Color(hex: "7CC86A")
            GeometryReader { g in
                VStack(spacing: 0) {
                    ZStack {
                        tint.opacity(0.55)
                        Text(loc?.glyph ?? "").font(.system(size: 140)).opacity(0.3)
                    }
                    .frame(height: g.size.height * Self.floorLine)
                    Rectangle().fill(Color.ink).frame(height: 3)
                    tint.opacity(0.9)
                }
            }
            .ignoresSafeArea()
        }
    }

    private var overPet: Bool {
        guard let d = dragging, d.item.category != .location else { return false }
        return petFrame.insetBy(dx: -24, dy: -24).contains(d.at)
    }

    private func pet(mood: PetMood, width w: CGFloat, feetY: CGFloat) -> some View {
        let petSize = min(w * 0.5, 230)
        return ZStack {
            PetView(mood: mood,
                    headgear: store.equipped(.headgear),
                    shirt: store.equipped(.shirt),
                    bottoms: store.equipped(.bottoms),
                    accessory: store.equipped(.accessory),
                    airborne: pose.y < -8,
                    cheering: cheering)
                .frame(width: petSize, height: petSize)
                // Read the resting frame before any motion so things placed around the pet stay put.
                .readFrame(in: Self.space) { petFrame = $0 }
                .scaleEffect(x: pose.scaleX * (overPet ? 1.1 : 1), y: pose.scaleY * (overPet ? 1.1 : 1), anchor: .bottom)
                .rotationEffect(.degrees(pose.rotation))
                .offset(x: pose.x, y: pose.y)
                .animation(.spring(duration: 0.2), value: overPet)
                .onTapGesture { run(.squash) }
                .position(x: w / 2, y: feetY - petSize / 2)

            Text(speech ?? mood.line).font(.pixel(16)).multilineTextAlignment(.center)
                .padding(10).pixelPanel()
                .frame(maxWidth: w - 40)
                .fixedSize()
                .position(x: w / 2, y: feetY - petSize * 1.25 - 30)
        }
    }

    /// Things placed relative to the pet, in home coordinates.
    @ViewBuilder
    private func objects(mood: PetMood, bounds: CGRect) -> some View {
        if petFrame != .zero {
            // Back to front, so piles nearer the viewer overlap the ones behind.
            ForEach(store.state.poops.sorted { $0.dy > $1.dy }) { p in
                let x = min(max(petFrame.midX + p.dx * petFrame.width, bounds.minX + 30), bounds.maxX - 30)
                let y = min(petFrame.maxY - p.dy * petFrame.height - 22, bounds.maxY - 20)
                PoopView(angry: mood == .angry)
                    .frame(width: 56 * (1 - p.dy * 0.4))
                    .padding(12)
                    .contentShape(Rectangle())
                    .onTapGesture { clean(p, at: CGPoint(x: x, y: y)) }
                    .position(x: x, y: y)
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
            }

            ForEach(puffs) { b in
                EffectBurst(glyph: b.glyph).position(b.at)
            }

            if store.state.pendingGifts > 0, rewards == nil {
                DroppingGift(fallFrom: petFrame.maxY + 120, count: store.state.pendingGifts, onTap: openGift)
                    .position(x: petFrame.midX, y: petFrame.maxY - 18)
                    // A new identity per pending count, so each next gift falls again.
                    .id(store.state.pendingGifts)
            }

            ForEach(bursts) { b in
                EffectBurst(glyph: b.glyph).position(b.at)
            }
        }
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
            ItemDrawer(title: "DRESS", tabs: ItemCategory.wearables, tab: $dressTab,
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
        case .tricks:
            ItemDrawer(title: "TRICKS", tab: .constant(.action),
                       entries: store.tricks.map { DrawerEntry(item: $0) },
                       emptyText: "No tricks yet.\nBrush to unlock some!",
                       footer: "\(store.tricks.count)/\(store.catalog.items(in: .action).count) · tap",
                       onClose: { drawer = nil },
                       onTap: perform,
                       onDrag: { dragging = ($0, $1) },
                       onDrop: drop)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        case .places:
            let places = store.catalog.items(in: .location)
            ItemDrawer(title: "PLACES", tab: .constant(.location),
                       entries: places.filter(store.isUnlocked).map { item in
                           let on = store.equipped(.location)?.id == item.id
                           return DrawerEntry(item: item, badge: on ? "HERE" : nil, highlighted: on)
                       },
                       emptyText: "No places yet.\nBrush to find more!",
                       footer: "\(places.filter(store.isUnlocked).count)/\(places.count) · tap",
                       onClose: { drawer = nil },
                       onTap: goTo,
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
            HStack(spacing: 8) {
                drawerButton("FEED", .feed, Color(hex: "9AF0B0"))
                drawerButton("DRESS", .dress, Color(hex: "C8B8FF"))
                drawerButton("TRICKS", .tricks, Color(hex: "9AD8F2"))
                drawerButton("PLACES", .places, Color(hex: "F5D88A"))
            }
        }
    }

    private func drawerButton(_ title: String, _ d: Drawer, _ fill: Color) -> some View {
        Button { drawer = d } label: { Text(title).frame(maxWidth: .infinity) }
            .buttonStyle(PixelButtonStyle(fill: fill, compact: true))
    }

    private func goTo(_ place: Item) {
        guard store.equipped(.location)?.id != place.id else { return }
        store.equip(place)
        say("Ooh, \(place.name)!")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: Gift

    private func openGift() {
        guard let r = store.openGift() else { return }
        withAnimation { rewards = r }
    }

    // MARK: Poop

    private func clean(_ p: Poop, at point: CGPoint) {
        withAnimation(.spring) { store.clean(p.id) }
        let puff = Burst(glyph: "💨", at: point)
        puffs.append(puff)
        Task { try? await Task.sleep(for: .seconds(1.4)); puffs.removeAll { $0.id == puff.id } }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if store.state.poops.isEmpty { say("Ahh, much better!") }
    }

    // MARK: Drag & drop

    private func drop(_ item: Item, at point: CGPoint) {
        let onPet = overPet
        dragging = nil
        switch item.category {
        case .food:
            guard onPet else { return }
            switch store.feed(item.id) {
            case .ate: say("Munch munch! \(item.glyph ?? "")"); run(.squash); cheer()
            case .angry: say("Hmph! Clean up first!"); run(.shake)
            case .full: say("I'm full!")
            case .none: break
            }
        case .location:
            guard !drawerFrame.contains(point) else { return }
            store.equip(item)
            say("Ooh, \(item.name)!")
        case .action:
            if onPet { perform(item) }
        default:
            guard onPet else { return }
            store.equip(item)
            say("Looking good! \(item.glyph ?? "")")
            run(.bounce)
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

    // MARK: Tricks

    private func perform(_ trick: Item) {
        switch store.perform(trick.id) {
        case .performed:
            say("*\(trick.name.uppercased())*")
            run(PetMotion(rawValue: trick.motion ?? "") ?? .jump)
            if let fx = trick.effect, petFrame != .zero {
                let side: CGFloat = Bool.random() ? 1 : -1
                let b = Burst(glyph: fx, at: CGPoint(x: petFrame.midX + side * petFrame.width * 0.45, y: petFrame.midY))
                bursts.append(b)
                Task { try? await Task.sleep(for: .seconds(1.4)); bursts.removeAll { $0.id == b.id } }
            }
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .angry:
            say("Hmph! Not until you clean up!")
            run(.shake)
        case .locked:
            break
        }
    }

    /// The happy closed-eye face for one second.
    private func cheer() {
        cheering = true
        Task {
            try? await Task.sleep(for: .seconds(1))
            cheering = false
        }
    }

    /// Plays a motion on the pet, cancelling any motion already running.
    private func run(_ motion: PetMotion) {
        motionTask?.cancel()
        motionTask = Task {
            for step in motion.steps(size: max(petFrame.width, 100)) {
                if Task.isCancelled { return }
                if step.duration == 0 { pose = step.pose; continue }
                withAnimation(.easeInOut(duration: step.duration)) { pose = step.pose }
                try? await Task.sleep(for: .seconds(step.duration))
            }
            pose = PetPose()
        }
    }

    #if DEBUG
    private var debugMenu: some View {
        Menu {
            Button("Finish brushing now") { store.completeBrushing() }
            Button("Add gift") { store.debugGiveGift() }
            Button("Feed (poop now)") { store.debugDropPoop() }
            Button("Make poops old (angry)") { store.debugAgePoops() }
            Button("Unlock all tricks") { store.debugUnlockAll(.action) }
            Button("Reset game", role: .destructive) { store.reset() }
        } label: {
            Image(systemName: "ladybug").font(.pixel(16)).padding(8).pixelPanel()
        }
    }
    #endif

    // MARK: Speech

    private func say(_ text: String) {
        speech = text
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            if speech == text { speech = nil }
        }
    }
}
