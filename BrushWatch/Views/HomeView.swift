import SwiftUI
import UIKit

/// The pet's room. The pet stands on the floor of the location background; poops, the dropped gift,
/// effects and the dragged item are drawn in layers positioned in the "home" coordinate space.
/// Feed, Dress, Tricks and Places open bottom drawers; items are dragged onto (and off) the pet.
struct HomeView: View {
    static let space = "home"

    /// Where the pet's feet stand, as a fraction of the full screen height. Background images are
    /// composed with their wall/floor line at `floorLine` (see README), so the pet stands on the floor.
    /// With a drawer open the pet steps back a little so the tray never covers it.
    static let floorLine = 0.53, feetLine = 0.61, feetLineWithDrawer = 0.555

    @Environment(GameStore.self) private var store
    @EnvironmentObject private var ble: BLEManager
    @State private var brushing = false
    @State private var showBrushSetup = false
    @State private var showProfiles = false
    @State private var showCalendar = false
    @Environment(ProfileStore.self) private var profiles
    @State private var musicOn = Sounds.shared.musicOn
    @State private var rewards: [Reward]?
    @State private var openedRainbow = false
    @State private var drawer: DrawerKind?
    @State private var dressTab: ItemCategory = .headgear
    @State private var speech: String?
    @State private var held: Held?
    @State private var petFrame: CGRect = .zero
    @State private var drawerFrame: CGRect = .zero
    @State private var pose = PetPose()
    @State private var cheering = false
    @State private var purring = false
    @State private var purrTask: Task<Void, Never>?
    @State private var motionTask: Task<Void, Never>?
    @State private var bursts: [Burst] = []

    struct Burst: Identifiable {
        let id = UUID()
        let icon: PixelIcon
        let at: CGPoint
    }

    /// The item under the finger, from a drawer or taken off the pet.
    struct Held: Equatable {
        enum Source: Equatable { case drawer, pet(ItemCategory), poop(UUID) }
        let item: Item
        let source: Source
        var at: CGPoint
        /// Where it came from, to fly back to when dropped somewhere useless.
        let home: CGPoint
        /// Set once released: the ghost animates to `at` with this scale, then disappears.
        var landing: (scale: CGFloat, fade: Bool)?

        static func == (a: Held, b: Held) -> Bool {
            a.item == b.item && a.source == b.source && a.at == b.at && a.landing?.scale == b.landing?.scale
        }

        /// Drawn above the finger so the finger doesn't hide it.
        static let lift: CGFloat = 44
        var visual: CGPoint { landing == nil ? CGPoint(x: at.x, y: at.y - Self.lift) : at }
    }

    private let drawerAnimation = Animation.spring(response: 0.38, dampingFraction: 0.86)

    var body: some View {
        GeometryReader { geo in
            let insets = geo.safeAreaInsets
            let fullHeight = geo.size.height + insets.top + insets.bottom
            let feetY = (drawer == nil ? Self.feetLine : Self.feetLineWithDrawer) * fullHeight - insets.top
            // Redraw every second so mood follows the clock (poops turning into anger).
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let mood = store.mood(at: ctx.date)
                ZStack {
                    background
                    pet(mood: mood, fullness: store.fullness(at: ctx.date), width: geo.size.width, feetY: feetY)
                    objects(mood: mood, bounds: CGRect(origin: .zero, size: geo.size))

                    VStack(spacing: 0) {
                        topBar(mood: mood, date: ctx.date).padding(.horizontal, 16)
                        Spacer()
                        if drawer == nil {
                            actions
                                .padding(.horizontal, 16).padding(.bottom, 8)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }

                    if let drawer {
                        VStack(spacing: 0) {
                            Spacer()
                            drawerView(drawer)
                                .readFrame(in: Self.space) { drawerFrame = $0 }
                        }
                        .transition(.offset(y: 460))
                    }

                    if let held { ghost(held) }

                    // Not shown: how many meals the pet has eaten (food and poop), for UI tests and VoiceOver.
                    Color.clear.frame(width: 1, height: 1)
                        .accessibilityElement()
                        .accessibilityLabel("\(store.state.mealsEaten + store.state.poopsEaten) meals")
                        .accessibilityIdentifier("meals")

                    if let rewards {
                        GiftOverlay(rewards: rewards, rainbow: openedRainbow) { withAnimation { self.rewards = nil } }
                            .transition(.opacity)
                    }
                }
                .coordinateSpace(name: Self.space)
                .animation(drawerAnimation, value: drawer)
                // The pet says how it feels when its mood changes (unless it's mid-sentence).
                .onChange(of: mood) { _, new in
                    // Complains when there's poop around; otherwise the mood shows on its face.
                    if speech == nil, new == .uneasy || new == .angry { speak(new == .angry ? .poopAngry : .poopUneasy) }
                }
                // The drawer's bottom row sits over the home indicator: make iOS wait before
                // treating an upward drag there as "go home", so items can be dragged out.
                .defersSystemGestures(on: drawer == nil ? [] : .bottom)
            }
        }
        .foregroundStyle(Color.ink)
        .task {
            // A hello with how the pet feels, then the bubble goes away.
            try? await Task.sleep(for: .seconds(0.6))
            if speech == nil { speak(greeting) }
            while !Task.isCancelled {
                store.tick()
                try? await Task.sleep(for: .seconds(1))
            }
        }
        .onChange(of: store.state.poops.count) { old, new in
            if new > old {
                // In order: the poop sound alone, then the pet says it pooped.
                let many = new - old > 1
                Voice.shared.stop()
                speech = nil
                let fart = Sounds.shared.play(many ? .bigFart : .fart)
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                Task {
                    try? await Task.sleep(for: .seconds(fart + 0.25))
                    speak(many ? .poopMany : .poopOne)
                }
            }
        }
        // A Philips Sonicare turning on starts brushing by itself.
        .onChange(of: ble.brushOn) { _, on in
            if on, !brushing { startBrushing() }
        }
        .onAppear {
            // Test hook: `-simulateBrushing` turns on a simulated brush shortly after launch.
            if ProcessInfo.processInfo.arguments.contains("-simulateBrushing") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { ble.simulate(true) }
            }
        }
        .fullScreenCover(isPresented: $brushing) {
            BrushingView(plan: BrushingPlan(duration: store.rules.brushDuration)) { store.completeBrushing() }
                .environmentObject(ble)
        }
        .sheet(isPresented: $showCalendar) {
            BrushCalendarSheet(history: BrushHistory(log: store.state.brushLog))
        }
        .sheet(isPresented: $showProfiles) {
            ProfilesSheet().environment(profiles)
        }
        .sheet(isPresented: $showBrushSetup) {
            BrushSetupView().environmentObject(ble)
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
            .id(name)
            .transition(.opacity.animation(.easeInOut(duration: 0.35)))
        } else {
            // Placeholder for places without art yet: tinted wall and floor split at the same line.
            let tint = loc?.tint ?? Color(hex: "7CC86A")
            GeometryReader { g in
                VStack(spacing: 0) {
                    tint.opacity(0.55)
                    .frame(height: g.size.height * Self.floorLine)
                    Rectangle().fill(Color.ink).frame(height: 3)
                    tint.opacity(0.9)
                }
            }
            .ignoresSafeArea()
            .id(loc?.id)
            .transition(.opacity.animation(.easeInOut(duration: 0.35)))
        }
    }

    /// The held item is over the pet (and would be eaten, worn or performed if dropped).
    private var overPet: Bool {
        guard let h = held, h.landing == nil, h.item.category != .location else { return false }
        let zone = petFrame.insetBy(dx: -28, dy: -28)
        return zone.contains(h.at) || zone.contains(h.visual)
    }

    private func pet(mood: PetMood, fullness: Double, width w: CGFloat, feetY: CGFloat) -> some View {
        let petSize = min(w * 0.5, 230)
        // A worn item being dragged off is hidden on the pet (but stays in place to keep its gesture alive).
        var lifted: ItemCategory? { if case .pet(let s)? = held?.source { s } else { nil } }
        return ZStack {
            PetView(mood: mood,
                    headgear: store.equipped(.headgear),
                    shirt: store.equipped(.shirt),
                    bottoms: store.equipped(.bottoms),
                    accessory: store.equipped(.accessory),
                    airborne: pose.y < -8,
                    cheering: cheering,
                    fullness: fullness,
                    lifted: lifted,
                    onGrab: grab,
                    onRelease: release)
                .frame(width: petSize, height: petSize)
                // Read the resting frame before any motion so things placed around the pet stay put.
                .readFrame(in: Self.space) { petFrame = $0 }
                .scaleEffect(x: pose.scaleX * (overPet ? 1.1 : 1), y: pose.scaleY * (overPet ? 1.1 : 1), anchor: .bottom)
                .rotationEffect(.degrees(pose.rotation))
                .offset(x: pose.x, y: pose.y)
                .animation(.spring(duration: 0.2), value: overPet)
                .onTapGesture { run(.squash); if !Voice.shared.isSpeaking { speak(.giggle) } }
                // Hold the pet: it purrs and is happy for as long as you hold.
                .onLongPressGesture(minimumDuration: 0.35, maximumDistance: 30, perform: {}, onPressingChanged: { pressing in
                    if pressing { schedulePurr() } else { stopPurring() }
                })
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("pet")
                .position(x: w / 2, y: feetY - petSize / 2)

            // Only while the pet is saying something; it fades away after.
            Text(speech ?? " ").font(.pixel(16)).multilineTextAlignment(.center)
                .padding(10).pixelPanel()
                .frame(maxWidth: w - 40)
                .fixedSize()
                .opacity(speech == nil ? 0 : 1)
                .scaleEffect(speech == nil ? 0.8 : 1, anchor: .bottom)
                .animation(.spring(duration: 0.3), value: speech)
                .accessibilityIdentifier("speech")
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
                    // Hidden (not removed) while it's being carried, so its drag keeps going.
                    .opacity(held?.source == .poop(p.id) ? 0 : 1)
                    .padding(12)
                    .contentShape(Rectangle())
                    .onTapGesture { clean(p, at: CGPoint(x: x, y: y)) }
                    // Drag a pile onto the pet to offer it as food.
                    .gesture(
                        DragGesture(minimumDistance: 8, coordinateSpace: .named(Self.space))
                            .onChanged { v in carryPoop(p, at: v.location, from: CGPoint(x: x, y: y)) }
                            .onEnded { v in offerPoop(p, at: v.location) }
                    )
                    .accessibilityIdentifier("poop")
                    .position(x: x, y: y)
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
            }

            if store.giftsWaiting > 0, rewards == nil {
                DroppingGift(fallFrom: petFrame.maxY + 120, count: store.giftsWaiting,
                             rainbow: store.nextGiftIsRainbow, onTap: openGift)
                    .position(x: petFrame.midX, y: petFrame.maxY - 18)
                    // A new identity per pending count, so each next gift falls again.
                    .id(store.giftsWaiting)
                    .accessibilityIdentifier(store.nextGiftIsRainbow ? "gift.rainbow" : "gift")
            }

            ForEach(bursts) { b in
                EffectBurst(icon: b.icon).position(b.at)
            }
        }
    }

    @ViewBuilder
    private func ghostIcon(_ h: Held) -> some View {
        if case .poop = h.source { PoopView(angry: false).frame(width: 56) } else { ItemIcon(item: h.item, size: 64) }
    }

    private func ghost(_ h: Held) -> some View {
        ghostIcon(h)
            .shadow(color: .black.opacity(h.landing == nil ? 0.35 : 0), radius: 0, x: 4, y: 6)
            .scaleEffect(h.landing?.scale ?? (overPet ? 1.25 : 1.1))
            .opacity(h.landing?.fade == true ? 0 : 1)
            .position(h.visual)
            .allowsHitTesting(false)
            .animation(.spring(duration: 0.15), value: overPet)
    }

    // MARK: HUD

    /// How full the tummy is: fills with food, empties slowly; full = huge panda that's about to poop.
    private func tummyMeter(_ f: Double, satisfied: Bool) -> some View {
        // Green when it's had its fill for this mealtime; otherwise green → orange → red as it stuffs itself.
        let color = satisfied && f >= 1 && store.state.digesting.isEmpty ? Color(hex: "5CC870")
            : f >= 0.85 ? Color(hex: "E84A5A") : f >= 0.5 ? Color(hex: "F2A23A") : Color(hex: "5CC870")
        return HStack(spacing: 6) {
            Image("item_food_apple").interpolation(.none).resizable().frame(width: 16, height: 16)
            GeometryReader { g in
                Rectangle().fill(color).frame(width: g.size.width * f)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .animation(.spring(duration: 0.4), value: f)
            }
            .frame(width: 64, height: 12)
            .background(Rectangle().fill(Color.white))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        }
        .padding(.horizontal, 8).padding(.vertical, 9)
        .pixelPanel()
        .accessibilityElement()
        .accessibilityLabel("Tummy \(Int((f * 100).rounded()))%\(satisfied ? " satisfied" : "")")
        .accessibilityIdentifier("tummy")
    }

    private func topBar(mood: PetMood, date: Date) -> some View {
        HStack(spacing: 8) {
            // Who's playing; tap to switch or add a player.
            Button { showProfiles = true } label: {
                HStack(spacing: 6) {
                    ProfileAvatar(profile: profiles.current, size: 26)
                    Text(profiles.current.name).font(.pixel(13)).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: 104, alignment: .leading)
                }
                .padding(.leading, 5).padding(.trailing, 8).padding(.vertical, 5)
                .pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("profile.chip")
            Spacer()
            Button {
                musicOn.toggle()
                Sounds.shared.musicOn = musicOn
            } label: {
                Image(systemName: musicOn ? "music.note" : "speaker.slash.fill")
                    .font(.system(size: 16, weight: .black)).frame(width: 22, height: 22)
                    .padding(8).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("music.toggle")
            #if DEBUG
            debugMenu
            #endif
            tummyMeter(store.tummy(at: date), satisfied: store.isSatisfied(at: date))
        }
    }

    /// How many brushes until the next Rainbow Box (a new place and a new trick).
    private var rainbowCountdown: some View {
        let left = store.brushesUntilRainbow, every = store.rules.rainbowEvery
        return HStack(spacing: 8) {
            GiftBoxView(rainbow: true).frame(width: 26)
            VStack(alignment: .leading, spacing: 3) {
                Text(left == 1 ? "Rainbow Box next brush!" : "Rainbow Box in \(left) brushes")
                    .font(.pixel(13))
                HStack(spacing: 3) {
                    ForEach(0..<every, id: \.self) { i in
                        Rectangle()
                            .fill(i < every - left ? Color(hex: "A65CF0") : Color.white)
                            .frame(width: 14, height: 7)
                            .overlay(Rectangle().stroke(Color.ink, lineWidth: 1.5))
                    }
                }
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .pixelPanel()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("rainbow.countdown")
    }

    private var actions: some View {
        VStack(spacing: 14) {
            HStack {
                rainbowCountdown
                Spacer()
            }
            HStack(spacing: 10) {
                // How many times we've brushed, big, with today's morning and night brushes. Tap for the calendar.
                let today = BrushHistory(log: store.state.brushLog).day(Date())
                Button { showCalendar = true } label: {
                    VStack(spacing: 2) {
                        Text("\(store.state.brushCount)").font(.pixel(28)).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.5)
                        Text("STREAK").font(.pixel(10))
                        HStack(spacing: 6) {
                            PixelIconView(icon: .sun, size: 12).opacity(today.morning ? 1 : 0.2)
                            PixelIconView(icon: .moon, size: 12).opacity(today.night ? 1 : 0.2)
                        }
                    }
                    .frame(width: 88, height: 70)
                    .pixelPanel(Color(hex: "FFE7A8"))
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Streak \(store.state.brushCount). Today: morning \(today.morning ? "done" : "not yet"), night \(today.night ? "done" : "not yet")")
                .accessibilityIdentifier("streak")

                Button { startBrushing() } label: {
                    Text("BRUSH TEETH").font(.pixel(22)).frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(PixelButtonStyle())
                .accessibilityIdentifier("open.brush")
            }
            HStack(spacing: 8) {
                ForEach(DrawerKind.allCases) { kind in
                    Button { openDrawer(kind) } label: { Text(kind.title).frame(maxWidth: .infinity) }
                        .buttonStyle(PixelButtonStyle(fill: kind.color, compact: true))
                        .accessibilityIdentifier("open.\(kind.rawValue)")
                }
            }
        }
    }

    /// Opens the brushing screen. It follows the real brush when one is connected or running.
    private func startBrushing() {
        drawer = nil
        brushing = true
    }

    // MARK: Drawers

    /// Opens a drawer; the pet asks for food (if it hasn't eaten in a while) or to be dressed.
    private func openDrawer(_ kind: DrawerKind) {
        drawer = kind
        guard speech == nil, store.mood != .angry else { return }
        switch kind {
        case .feed:
            if store.isHungry { speak(.hungry) }
        case .dress:
            if Bool.random() { speak(.dressAsk) }
        default: break
        }
    }

    private func drawerView(_ kind: DrawerKind) -> some View {
        let liftedID: String? = held?.source == .drawer ? held?.item.id : nil
        let close = { drawer = nil }
        switch kind {
        case .feed:
            // Foods we have first, then every other food as a silhouette.
            let have = Set(store.pantry.map(\.item.id))
            let missing = store.catalog.items(in: .food).filter { !have.contains($0.id) }
            return ItemDrawer(kind: kind, tab: .constant(.food),
                              entries: store.pantry.map { DrawerEntry(item: $0.item, badge: "x\($0.count)") }
                                + missing.map { DrawerEntry(item: $0, locked: true) },
                              emptyText: "No food yet.\nBrush your teeth to earn gifts!",
                              counter: "\(store.pantry.reduce(0) { $0 + $1.count }) snacks",
                              liftedID: liftedID,
                              onClose: close, onTap: { _ in speak(.hungry) },
                              onDrag: dragFromDrawer, onDrop: dropFromDrawer, onCancel: cancelDrag,
                              onLocked: { _ in speak(.locked) })
        case .dress:
            let items = store.catalog.items(in: dressTab)
            let owned = items.filter(store.isUnlocked)
            return ItemDrawer(kind: kind, tabs: ItemCategory.wearables, tab: $dressTab,
                              entries: owned.map { item in
                                  let on = store.equipped(item.category)?.id == item.id
                                  return DrawerEntry(item: item, badge: on ? "ON" : nil, highlighted: on)
                              } + items.filter { !store.isUnlocked($0) }.map { DrawerEntry(item: $0, locked: true) },
                              emptyText: "No \(dressTab.title.lowercased()) yet.\nBrush to find more!",
                              counter: "\(owned.count)/\(items.count)",
                              liftedID: liftedID,
                              onClose: close, onTap: tapWearable,
                              onDrag: dragFromDrawer, onDrop: dropFromDrawer, onCancel: cancelDrag,
                              onLocked: { _ in speak(.locked) })
        case .tricks:
            return ItemDrawer(kind: kind, tab: .constant(.action),
                              entries: store.tricks.map { DrawerEntry(item: $0) }
                                + store.catalog.items(in: .action).filter { !store.isUnlocked($0) }.map { DrawerEntry(item: $0, locked: true) },
                              emptyText: "No tricks yet.\nBrush to unlock some!",
                              counter: "\(store.tricks.count)/\(store.catalog.items(in: .action).count)",
                              liftedID: liftedID,
                              onClose: close, onTap: perform,
                              onDrag: dragFromDrawer, onDrop: dropFromDrawer, onCancel: cancelDrag,
                              onLocked: { _ in speak(.locked) })
        case .places:
            let places = store.catalog.items(in: .location)
            // Places with real art first.
            let owned = places.filter(store.isUnlocked).sorted { ($0.sprite != nil ? 0 : 1) < ($1.sprite != nil ? 0 : 1) }
            return ItemDrawer(kind: kind, tab: .constant(.location),
                              entries: owned.map { item in
                                  let here = store.equipped(.location)?.id == item.id
                                  return DrawerEntry(item: item, badge: here ? "HERE" : nil, highlighted: here)
                              } + places.filter { !store.isUnlocked($0) }.map { DrawerEntry(item: $0, locked: true) },
                              emptyText: "No places yet.\nBrush to find more!",
                              counter: "\(owned.count)/\(places.count)",
                              liftedID: liftedID,
                              onClose: close, onTap: goTo,
                              onDrag: dragFromDrawer, onDrop: dropFromDrawer, onCancel: cancelDrag,
                              onLocked: { _ in speak(.locked) })
        }
    }

    /// Tap a worn item in the drawer to take it off; tapping anything else explains dragging.
    private func tapWearable(_ item: Item) {
        if store.equipped(item.category)?.id == item.id {
            takeOff(item.category)
        } else {
            speak(.dressAsk)
        }
    }

    private func goTo(_ place: Item) {
        guard store.equipped(.location)?.id != place.id else { return }
        withAnimation(.easeInOut(duration: 0.35)) { store.equip(place) }
        speak(.teleport)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: Drag & drop

    private func dragFromDrawer(_ item: Item, at: CGPoint, from: CGPoint) {
        if held == nil {
            held = Held(item: item, source: .drawer, at: at, home: from)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else if held?.landing == nil {
            held?.at = at
        }
    }

    private func dropFromDrawer(_ item: Item, at point: CGPoint, from: CGPoint) {
        guard held?.landing == nil else { return }
        held?.at = point
        let onPet = overPet
        var used = false
        switch item.category {
        case .food where onPet:
            switch store.feed(item.id) {
            case .ate:
                run(.squash); cheer(); Sounds.shared.play(.chew); used = true
                // Chews first, then says thank you.
                // Full now: it says so (and will poop); otherwise thank you.
                // The meal that fills the tummy gets no words: the poop (and its line) comes right after.
                if store.fullness < 1 {
                    Task { try? await Task.sleep(for: .seconds(0.9)); speak(.foodThanks) }
                }
            case .angry: speak(.cleanFirst); run(.shake)
            case .full: speak(.full)
            case .none: break
            }
        case .location where !drawerFrame.contains(point):
            goTo(item); used = true
        case .action where onPet:
            perform(item); used = true
        case .headgear, .shirt, .bottoms, .accessory:
            if onPet {
                store.equip(item)
                speak(.dressNice)
                run(.bounce); used = true
            }
        default:
            break
        }
        if used {
            land(at: CGPoint(x: petFrame.midX, y: petFrame.midY), scale: 0.2)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        } else {
            flyHome()
        }
    }

    private func cancelDrag(_ item: Item) { flyHome() }

    /// Stand-in item for a poop pile being carried (only its category matters: it's "food").
    private static let poopItem = Item(id: "poop", name: "Poop", category: .food, rarity: .common)

    private func carryPoop(_ p: Poop, at: CGPoint, from: CGPoint) {
        if held == nil {
            held = Held(item: Self.poopItem, source: .poop(p.id), at: at, home: from)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else if held?.landing == nil {
            held?.at = at
        }
    }

    private func offerPoop(_ p: Poop, at point: CGPoint) {
        guard held?.source == .poop(p.id), held?.landing == nil else { return }
        held?.at = point
        guard overPet else { flyHome(); return }
        switch store.offerPoop(p.id) {
        case .ate:
            run(.squash); cheer()
            Sounds.shared.play(.chew)
            land(at: CGPoint(x: petFrame.midX, y: petFrame.midY), scale: 0.2)
        case .refused:
            speak(store.mood == .angry ? .cleanFirst : .refusePoop)
            run(.shake)
            flyHome()
        }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    /// Start (or continue) dragging a worn item off the pet.
    private func grab(_ slot: ItemCategory, at: CGPoint, from: CGPoint) {
        if held == nil {
            stopPurring(silently: true)  // a drag, not a cuddle
            guard let item = store.equipped(slot) else { return }
            held = Held(item: item, source: .pet(slot), at: at, home: from)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else if held?.landing == nil {
            held?.at = at
        }
    }

    /// Dropped back on the pet: keep it on. Anywhere else: it comes off.
    private func release(_ slot: ItemCategory, at point: CGPoint, from: CGPoint) {
        guard case .pet(slot)? = held?.source, held?.landing == nil else { return }
        held?.at = point
        if petFrame.insetBy(dx: -8, dy: -8).contains(point) {
            flyHome()
        } else {
            takeOff(slot, animateFrom: true)
        }
    }

    private func takeOff(_ slot: ItemCategory, animateFrom ghost: Bool = false) {
        guard let item = store.equipped(slot) else { return }
        store.unequip(slot)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if ghost {
            // Into the open drawer if there is one, else just poof where it was dropped.
            if drawerFrame != .zero, drawer != nil {
                land(at: CGPoint(x: drawerFrame.midX, y: drawerFrame.minY + 60), scale: 0.4)
            } else {
                land(at: held?.visual ?? .zero, scale: 0.4)
            }
        }
    }

    private func flyHome() {
        guard let h = held else { return }
        land(at: h.home, scale: 0.6)
    }

    /// Animates the ghost to a point while shrinking and fading, then removes it.
    private func land(at point: CGPoint, scale: CGFloat) {
        guard held != nil else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            held?.at = point
            held?.landing = (scale, true)
        }
        Task {
            try? await Task.sleep(for: .seconds(0.3))
            held = nil
        }
    }

    // MARK: Gift

    private func openGift() {
        openedRainbow = store.nextGiftIsRainbow
        guard let r = store.openGift() else { return }
        withAnimation { rewards = r }
    }

    // MARK: Poop

    private func clean(_ p: Poop, at point: CGPoint) {
        withAnimation(.spring) { store.clean(p.id) }
        burst(.puff, at: point)
        Sounds.shared.play(.pop, volume: 0.7)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if store.state.poops.isEmpty { speak(.relief) }
    }

    private func burst(_ icon: PixelIcon, at point: CGPoint) {
        let b = Burst(icon: icon, at: point)
        bursts.append(b)
        Task { try? await Task.sleep(for: .seconds(1.4)); bursts.removeAll { $0.id == b.id } }
    }

    // MARK: Tricks

    private func perform(_ trick: Item) {
        switch store.perform(trick.id) {
        case .performed:
            say(Lines.trick(trick))
            run(PetMotion(rawValue: trick.motion ?? "") ?? .jump)
            Sounds.shared.play(named: trick.sound)
            if trick.motion == "rocket" {
                rocketEffects()
            } else if petFrame != .zero {
                burst(.sparkle, at: CGPoint(x: petFrame.midX, y: petFrame.minY))
            }
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .angry:
            speak(.notUntilClean)
            run(.shake)
        case .locked:
            break
        }
    }

    /// Flames on takeoff, the moon and stars while it's up in space, a puff on landing.
    private func rocketEffects() {
        guard petFrame != .zero else { return }
        let base = CGPoint(x: petFrame.midX, y: petFrame.maxY)
        Task {
            for i in 0..<6 {
                burst(i % 2 == 0 ? .flame : .puff, at: CGPoint(x: base.x + CGFloat.random(in: -20...20), y: base.y))
                try? await Task.sleep(for: .seconds(0.12))
            }
            try? await Task.sleep(for: .seconds(0.4))
            for (g, x) in [(PixelIcon.moon, 0.25), (.star, 0.6), (.sparkle, 0.8), (.planet, 0.4)] {
                burst(g, at: CGPoint(x: petFrame.minX + petFrame.width * x, y: max(60, petFrame.minY - 40)))
                try? await Task.sleep(for: .seconds(0.15))
            }
            try? await Task.sleep(for: .seconds(0.9))
            burst(.puff, at: base)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }

    // MARK: Purring

    private func schedulePurr() {
        purrTask?.cancel()
        purrTask = Task {
            try? await Task.sleep(for: .seconds(0.35))
            guard !Task.isCancelled else { return }
            startPurring()
        }
    }

    private func startPurring() {
        guard !purring else { return }
        purring = true
        cheering = true
        speak(.purr)
        purrTask = Task {
            var beat = 0
            while !Task.isCancelled {
                if beat % 3 == 0 { run(.purr) }
                if beat > 0, !Voice.shared.isSpeaking { speak(.purr) }
                if beat % 2 == 0, petFrame != .zero {
                    burst(.heart, at: CGPoint(x: petFrame.midX + CGFloat.random(in: -50...50), y: petFrame.minY + 20))
                }
                UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
                beat += 1
                try? await Task.sleep(for: .seconds(0.3))
            }
        }
    }

    /// Stops purring; `silently` skips the giggle (e.g. when the touch turned into dragging an item off).
    private func stopPurring(silently: Bool = false) {
        purrTask?.cancel()
        purrTask = nil
        guard purring else { return }
        purring = false
        cheering = false
        Voice.shared.stop()
        if silently { speech = nil; return }
        speak(.tickle)
    }

    /// The happy closed-eye face for one second.
    private func cheer() {
        cheering = true
        Task {
            try? await Task.sleep(for: .seconds(1))
            if !purring { cheering = false }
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
            Button("Add rainbow box") { store.debugGiveRainbow() }
            Button("Feed (poop now)") { store.debugDropPoop() }
            Button("Next mealtime (hungry)") { store.debugMakeHungry() }
            Button("Make poops old (angry)") { store.debugAgePoops() }
            Button("Unlock all tricks") { store.debugUnlockAll(.action) }
            Button(ble.simulating ? "Simulated brush: turn OFF" : "Simulated brush: turn ON") { ble.simulate(!ble.simulating) }
            Button("Reset game", role: .destructive) { store.reset() }
        } label: {
            Image(systemName: "ladybug").font(.pixel(16)).padding(8).pixelPanel()
        }
    }
    #endif

    // MARK: Speech

    /// The pet says one of its recorded lines; the bubble shows what it says until it's done.
    private func speak(_ line: VoiceLine) {
        guard let said = Voice.shared.say(line) else { return }
        speech = said.text
        let text = said.text
        Task {
            try? await Task.sleep(for: .seconds(max(1.8, said.duration + 0.6)))
            if speech == text { speech = nil }
        }
    }

    /// Hello when the home screen opens: about the poop if there is some, hungry if it hasn't eaten
    /// for a while, otherwise time to brush.
    private var greeting: VoiceLine {
        switch store.mood {
        case .angry: return .poopAngry
        case .uneasy: return .poopUneasy
        default:
            return store.isHungry ? .hungry : .brushPrompt
        }
    }

    /// Shows an action subtitle (a trick), then hides it.
    private func say(_ text: String) {
        speech = text
        let seconds = min(4.5, max(2.2, Double(text.count) * 0.09))
        Task {
            try? await Task.sleep(for: .seconds(seconds))
            if speech == text { speech = nil }
        }
    }
}
