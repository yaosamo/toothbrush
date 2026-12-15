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
    @Environment(\.scenePhase) private var scenePhase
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
    /// Mid-flight to or from space: taps and tricks wait until it has arrived.
    @State private var traveling = false
    /// While in space, an alien drops by now and then with a candy.
    @State private var alien: AlienTrip?
    @State private var nextAlien = Date.now + .random(in: Rules.current.alienFirst)
    /// Laser Eyes is on: taps on the background fire the laser and burn holes in it (never removed while it's on).
    @State private var laserOn = false
    @State private var laser = LaserState()
    /// A wave of alien ships swooping around in space (blast them with the laser).
    @State private var ships: ShipWave?
    @State private var nextShips = Date.now
    @State private var shipsShot = 0
    /// The moon rock, treasure or gem just found, shown big until it's sent to the museum.
    @State private var moonReveal: MoonRock?
    /// The museum is open; the pet shrinks and hops in through its little entrance (at `entranceFrame`).
    @State private var inMuseum = false
    /// Randomly chosen CC0 track for the current Art Class session.
    @State private var artTrack: Sounds.Track = .randomArtTrack()
    @State private var entranceFrame: CGRect = .zero
    /// Debug builds: the 🐞 menu is hidden until the pet is tapped in the secret rhythm (see `secretTap`).
    @AppStorage("debugMenuShown") private var debugShown = false
    @State private var petTaps: [Date] = []
    /// Treasure Detector mode, where the treasure is buried (nil: none right now), and where the detector is.
    @State private var detecting = false
    @State private var treasureSpot: CGPoint?
    @State private var detectorAt: CGPoint?
    /// Hidden gemstones lying in the scene; zaps and strikes counted toward the next one.
    @State private var looseGems: [LooseGem] = []
    @State private var laserZaps = 0
    @State private var laserGemAfter = 6
    @State private var dummyStrikes = 0
    /// Time to brush: everything else waits (see `Rules.brushFirst`). Checked every second.
    @State private var brushFirst = false
    /// The BRUSH TEETH button hops when something else was tapped first.
    @State private var brushNudge = false
    /// The giant pet is standing on the Earth (the end of a rainbow tummy).
    @State private var giant = false
    /// The Art trick's drawing lessons are open.
    @State private var art = false
    /// The Piano trick's keyboard is out.
    @State private var piano = false
    /// Kung fu tricks bring out a wooden training dummy next to the pet to strike (hidden again after a while).
    @State private var dummyShown = false
    @State private var dummyHit: Date?
    @State private var dummyTask: Task<Void, Never>?
    /// The kung fu pose held during a kung fu trick.
    @State private var kungFu: Panda.Move?
    /// The blue tractor's current trip across the room (nil when it's not around), and when it comes next.
    @State private var tractor: TractorTrip?
    @State private var nextTractor = Date.now + .random(in: Rules.current.tractorFirst)

    struct AlienTrip: Identifiable { let id = UUID(); let candy: Item }

struct TractorTrip: Identifiable {
        let id = UUID()
        let leftToRight = Bool.random()
        /// Seconds in when it blows up, if this one does.
        let boomAt: Double?
    }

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
            let feetY = (drawer == nil && !piano ? Self.feetLine : Self.feetLineWithDrawer) * fullHeight - insets.top
            // Redraw every second so mood follows the clock (poops turning into anger).
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let mood = store.mood(at: ctx.date)
                ZStack {
                    background
                    BurnHolesLayer(laser: laser, active: laserOn && drawer == nil && rewards == nil && !traveling,
                                   space: Self.space, onZap: fireLaser)
                    DetectorLayer(spot: treasureSpot,
                                  active: detecting && drawer == nil && rewards == nil && moonReveal == nil && !traveling,
                                  space: Self.space, at: $detectorAt, onFound: digUp)
                    // Behind the pet, rolling along the back of the floor.
                    if let trip = tractor {
                        TractorDrive(leftToRight: trip.leftToRight, width: geo.size.width,
                                     groundY: Self.floorLine * fullHeight - insets.top + 14,
                                     onWheelie: tractorGem, boomAt: trip.boomAt, onBoom: { _ in startled() }) { tractor = nil }
                            .id(trip.id)
                    }
                    if piano, petFrame != .zero {
                        let h = petFrame.height * 0.62
                        ToyPiano()
                            .frame(height: h)
                            .position(x: max(petFrame.minX - 10, h * 0.55), y: petFrame.maxY - h / 2 - 4)
                            .transition(.scale(scale: 0.05, anchor: .bottom).combined(with: .opacity))
                    }
                    if dummyShown, petFrame != .zero {
                        let h = petFrame.height * 0.85
                        TrainingDummy(hitAt: dummyHit)
                            .frame(height: h)
                            .position(x: min(petFrame.maxX + 26, geo.size.width - h * 0.3), y: petFrame.maxY - h / 2 - 4)
                            .transition(.scale(scale: 0.05, anchor: .bottom).combined(with: .opacity))
                    }
                    pet(mood: mood, fullness: store.fullness(at: ctx.date), width: geo.size.width, feetY: feetY)
                    // In front of the pet, under the beam.
                    if let ships {
                        ShipsView(wave: ships)
                    }
                    LaserBeamLayer(laser: laser)
                    if let trip = alien, store.state.inSpace {
                        AlienVisit(target: CGPoint(x: petFrame.midX, y: petFrame.minY + 10), width: geo.size.width,
                                   candy: trip.candy, onGift: { alienGift(trip.candy) }, onDone: { alien = nil })
                            .id(trip.id)
                    }
                    objects(mood: mood, bounds: CGRect(origin: .zero, size: geo.size))

                    VStack(spacing: 0) {
                        topBar(mood: mood, date: ctx.date).padding(.horizontal, 16)
                        // The museum, home of every moon rock, treasure and gem. Out of the way of the laser and detector.
                        HStack {
                            MuseumEntrance(found: store.collection.count, total: store.exhibits.count,
                                           news: store.museumHasNews, onTap: enterMuseum)
                                .readFrame(in: Self.space) { entranceFrame = $0 }
                                .opacity(laserOn || detecting ? 0.35 : 1)
                                .allowsHitTesting(!laserOn && !detecting)
                                .animation(.spring(response: 0.4, dampingFraction: 0.55), value: store.collection.count)
                            Spacer()
                        }
                        .padding(.horizontal, 16).padding(.top, 10)
                        Spacer()
                        HStack(spacing: 12) {
                            if store.state.inSpace, drawer == nil, !piano, !traveling {
                                Button { returnToEarth() } label: {
                                    Text("BACK TO EARTH").font(.pixel(16)).padding(.horizontal, 8)
                                }
                                .buttonStyle(PixelButtonStyle(fill: Color(hex: "3C7FD8"), compact: true))
                                .padding(.bottom, 12)
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                                .accessibilityIdentifier("space.return")
                            }
                            if detecting, drawer == nil, !piano {
                                Button { stopDetecting() } label: {
                                    Text("DETECTOR OFF").font(.pixel(16)).padding(.horizontal, 8)
                                }
                                .buttonStyle(PixelButtonStyle(fill: Color(hex: "3C7FD8"), compact: true))
                                .padding(.bottom, 12)
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                                .accessibilityIdentifier("detector.off")
                            }
                            if laserOn, drawer == nil, !piano {
                                Button { laserOff() } label: {
                                    Text("LASER OFF \(Int(store.laserLeft.rounded(.up)))").font(.pixel(16)).monospacedDigit().padding(.horizontal, 8)
                                }
                                .buttonStyle(PixelButtonStyle(fill: Color(hex: "E83A2A"), compact: true))
                                .padding(.bottom, 12)
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                                .accessibilityIdentifier("laser.off")
                            }
                        }
                        if drawer == nil, !piano {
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

                    // The detector, held over the finger (above the pet).
                    if detecting, let at = detectorAt {
                        let c = DetectorLayer.closeness(at, treasureSpot)
                        VStack(spacing: 2) {
                            Text(treasureSpot == nil ? "NOTHING" : c > 0.75 ? "HOT!" : c > 0.4 ? "WARM" : "COLD")
                                .font(.pixel(13)).foregroundStyle(.white)
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(c > 0.75 ? Color(hex: "E83A2A") : c > 0.4 ? Color(hex: "FF9A3D") : Color(hex: "3C7FD8"))
                                .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
                            MetalDetector(closeness: c).frame(height: 96)
                        }
                        // The coil sits a little above the finger, so the finger doesn't hide it.
                        .position(x: at.x + 8, y: at.y - 78)
                        .allowsHitTesting(false)
                    }

                    // Hidden gemstones that turned up, waiting to be picked up.
                    ForEach(looseGems) { g in
                        LooseGemView(gem: g) { pickUp(g) }
                    }

                    if piano {
                        VStack(spacing: 0) {
                            Spacer()
                            PianoPanel(onNote: pianoNote, onSong: pianoSong, onClose: closePiano)
                        }
                        .transition(.offset(y: 460))
                    }

                    if let held { ghost(held) }

                    // Not shown: how many meals the pet has eaten (food and poop), for UI tests and VoiceOver.
                    Color.clear.frame(width: 1, height: 1)
                        .accessibilityElement()
                        .accessibilityLabel("\(store.state.mealsEaten + store.state.poopsEaten) meals")
                        .accessibilityIdentifier("meals")

                    if let rock = moonReveal {
                        MoonRockReveal(rock: rock) {
                            withAnimation { moonReveal = nil }
                            Sounds.shared.play(.pop)
                        }
                        .transition(.opacity)
                    }
                    if let rewards {
                        GiftOverlay(rewards: rewards, rainbow: openedRainbow) { withAnimation { self.rewards = nil } }
                            .transition(.opacity)
                    }
                    if giant {
                        GiantView(mood: mood, onDone: smallAgain).transition(.opacity)
                    }
                    if art {
                        ArtView(mood: mood) { withAnimation(.easeInOut(duration: 0.3)) { art = false } }
                            .transition(.move(edge: .bottom))
                    }
                    if inMuseum {
                        MuseumView(exhibits: store.exhibits, mood: mood, onLeave: leaveMuseum)
                            .transition(.opacity)
                    }
                }
                .coordinateSpace(name: Self.space)
                .onChange(of: geo.size, initial: true) { _, s in lastSize = s }
                .animation(drawerAnimation, value: drawer)
                // The pet says how it feels when its mood changes (unless it's mid-sentence).
                .onChange(of: mood) { _, new in
                    // Complains when there's poop around; otherwise the mood shows on its face.
                    if speech == nil, new == .uneasy || new == .angry { speak(greeting) }
                }
                // The drawer's bottom row sits over the home indicator: make iOS wait before
                // treating an upward drag there as "go home", so items can be dragged out.
                // In the museum, the pad is by the edges too: without this its touches arrive late.
                .defersSystemGestures(on: inMuseum || art ? .all : drawer == nil ? [] : .bottom)
            }
        }
        .foregroundStyle(Color.ink)
        .onChange(of: store.giantReady, initial: true) { _, ready in if ready { becomeGiant() } }
        // Space music while the pet is up there (the Moon included, and as a giant); museum & Art Class have their own.
        .onChange(of: art) { _, open in if open { artTrack = .randomArtTrack() } }
        .onChange(of: inMuseum ? Sounds.Track.museum : art ? artTrack : store.state.inSpace || giant ? .space : .home, initial: true) { _, track in
            Sounds.shared.setHomeTrack(track)
        }
        .task {
            // A hello with how the pet feels, then the bubble goes away.
            brushFirst = store.mustBrushFirst
            try? await Task.sleep(for: .seconds(0.6))
            if speech == nil { speak(greeting) }
            while !Task.isCancelled {
                store.tick()
                if brushFirst != store.mustBrushFirst {
                    withAnimation { brushFirst = store.mustBrushFirst }
                    // It just got to be brushing time.
                    if brushFirst, rewards == nil, !traveling, !inMuseum, !art, !brushing { speak(.brushPrompt) }
                }
                if rewards == nil, !brushFirst, !traveling, !inMuseum, !art, store.maybeStartRainbowTummy() {
                    Sounds.shared.play(.boing)
                    say("My tummy went RAINBOW! Feed me lots!")
                }
                maybeSendTractor()
                maybeSendAlien()
                maybeSendShips(size: lastSize)
                try? await Task.sleep(for: .seconds(1))
            }
        }
        // Laser Eyes runs down while it can fire, and switches off when it's empty.
        .task(id: laserRunning) {
            guard laserRunning else { return }
            var last = Date.now
            while !Task.isCancelled, laserOn {
                try? await Task.sleep(for: .seconds(min(1, max(store.laserLeft, 0.05))))
                // Also counts the last part of a second when it's interrupted.
                store.useLaser(min(Date.now.timeIntervalSince(last), 1.5))
                last = .now
                if store.laserLeft <= 0.01, laserOn {
                    store.useLaser(1)
                    laserOff()
                    say(Self.laserEmpty)
                }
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
            laserGemAfter = .random(in: store.rules.gemLaserZaps)
            // Test hook: `-simulateBrushing` turns on a simulated brush shortly after launch.
            if ProcessInfo.processInfo.arguments.contains("-simulateBrushing") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { ble.simulate(true) }
            }
        }
        .fullScreenCover(isPresented: $brushing) {
            BrushingView(plan: BrushingPlan(duration: store.rules.brushDuration)) {
                store.completeBrushing()
                brushFirst = store.mustBrushFirst
            }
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
        if store.state.inSpace, store.state.onMoon {
            MoonSurfaceBackground(horizon: Self.floorLine)
                .transition(.opacity.animation(.easeInOut(duration: 0.6)))
        } else if store.state.inSpace {
            SpaceBackground(onMoonTap: flyToMoon)
                .transition(.opacity.animation(.easeInOut(duration: 0.6)))
        } else if let name = loc?.sprite, UIImage(named: name) != nil {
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
        let s = store.petScale
        let zone = CGRect(x: petFrame.midX - petFrame.width * s / 2, y: petFrame.maxY - petFrame.height * s,
                          width: petFrame.width * s, height: petFrame.height * s).insetBy(dx: -28, dy: -28)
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
                    airborne: pose.y < -8 || floatingInSpace,
                    laserEyes: laserOn,
                    move: kungFu,
                    cheering: cheering,
                    fullness: fullness,
                    lifted: lifted,
                    onGrab: grab,
                    onRelease: release)
                .frame(width: petSize, height: petSize)
                // Only the pet's own square is tappable, not the extra room drawn for a fat belly on either side.
                .contentShape(Rectangle())
                // Read the resting frame before any motion so things placed around the pet stay put.
                .readFrame(in: Self.space) { petFrame = $0 }
                // Rainbow tummy: bigger with every bite.
                .scaleEffect(store.petScale, anchor: .bottom)
                .animation(.spring(response: 0.5, dampingFraction: 0.45), value: store.petScale)
                .scaleEffect(x: pose.scaleX * (overPet ? 1.1 : 1), y: pose.scaleY * (overPet ? 1.1 : 1), anchor: .bottom)
                .rotationEffect(.degrees(pose.rotation))
                .offset(x: pose.x, y: pose.y)
                // Weightless in space: a slow bob and sway (on top of any trick it's doing).
                .spaceFloat(floatingInSpace && !traveling, seed: 3, amplitude: 10)
                .animation(.spring(duration: 0.2), value: overPet)
                .onTapGesture { secretTap(); guard !traveling else { return }; run(.squash); if !Voice.shared.isSpeaking { speak(.giggle) } }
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
                // Over its head, but below the museum entrance.
                .position(x: w / 2, y: max(feetY - petSize * 1.25 - 30, min(entranceFrame.maxY + 30, feetY - petSize * 1.1 - 20)))
        }
    }

    /// Things placed relative to the pet, in home coordinates.
    @ViewBuilder
    private func objects(mood: PetMood, bounds: CGRect) -> some View {
        if petFrame != .zero {
            // Back to front, so piles nearer the viewer overlap the ones behind.
            let floating = floatingInSpace
            ForEach(store.state.poops.sorted { $0.dy > $1.dy }) { p in
                let spot = poopSpot(p, floating: floating, bounds: bounds)
                let x = spot.x, y = spot.y
                let seed = Int(p.id.uuid.0) << 8 | Int(p.id.uuid.1)
                PoopView(angry: mood == .angry)
                    .frame(width: 56 * (1 - p.dy * 0.4))
                    // In space it drifts and slowly tumbles, each pile its own way.
                    .spaceFloat(floating, seed: seed, amplitude: 14, spin: seed % 2 == 0 ? 18 : -14)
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
                    // Lifts off the floor (or settles back) as the pet goes to space and returns.
                    .animation(.easeInOut(duration: 1.4), value: floating)
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
            }

            if store.moonGiftReady, store.state.onMoon, store.state.inSpace, !traveling, moonReveal == nil {
                DroppingGift(fallFrom: petFrame.maxY + 160, count: 1, onTap: openMoonGift)
                    .position(x: min(petFrame.maxX + 20, bounds.width - 50), y: petFrame.maxY - 18)
                    .accessibilityIdentifier("gift.moon")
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

    /// Where a pile sits: on the floor around the pet, or in space floating around it at its own height,
    /// kept clear of the pet's body.
    private func poopSpot(_ p: Poop, floating: Bool, bounds: CGRect) -> CGPoint {
        let clampX = { (x: CGFloat) in min(max(x, bounds.minX + 30), bounds.maxX - 30) }
        guard floating else {
            return CGPoint(x: clampX(petFrame.midX + p.dx * petFrame.width),
                           y: min(petFrame.maxY - p.dy * petFrame.height - 22, bounds.maxY - 20))
        }
        let side: Double = p.dx < 0 ? -1 : 1
        let dx = abs(p.dx) < 0.62 ? side * (0.62 + abs(p.dx) * 0.4) : p.dx
        let height = Double(p.id.uuid.2) / 255   // 0 = level with the feet, 1 = above the head
        return CGPoint(x: clampX(petFrame.midX + dx * petFrame.width),
                       y: max(petFrame.maxY - petFrame.height * (0.1 + 1.0 * height), bounds.minY + 120))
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

    /// The tummy meter gone rainbow: stripes run along it, and it fills on the way to giant.
    private func rainbowMeter(_ f: Double) -> some View {
        HStack(spacing: 6) {
            Image("item_food_apple").interpolation(.none).resizable().frame(width: 16, height: 16)
            TimelineView(.periodic(from: .now, by: 0.1)) { ctx in
                let shift = Int(ctx.date.timeIntervalSinceReferenceDate * 10) % 12
                Canvas { c, size in
                    let colors = ["E84A5A", "FF9A3D", "F7D23E", "5CC870", "3C8CE0", "A65CF0"]
                    for i in 0..<Int(size.width / 4) + 1 {
                        let x = CGFloat(i) * 4, on = x < max(size.width * f, 6)
                        c.fill(Path(CGRect(x: x, y: 0, width: 4, height: size.height)),
                               with: .color(Color(hex: colors[((i + 12 - shift) / 2) % 6]).opacity(on ? 1 : 0.3)))
                    }
                }
            }
            .frame(width: 64, height: 12)
            .background(Rectangle().fill(Color.white))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        }
        .padding(.horizontal, 8).padding(.vertical, 9)
        .pixelPanel(Color(hex: "FFF3B0"))
        .accessibilityElement()
        .accessibilityLabel("Rainbow tummy \(Int((f * 100).rounded()))%")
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
            if debugShown || ProcessInfo.processInfo.arguments.contains("-uiTesting") { debugMenu }
            #endif
            if store.state.rainbowTummy {
                rainbowMeter(Double(store.state.rainbowBites) / Double(store.rules.rainbowTummyMeals))
            } else {
                tummyMeter(store.tummy(at: date), satisfied: store.isSatisfied(at: date))
            }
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
                .scaleEffect(brushNudge ? 1.1 : 1)
                .overlay(alignment: .top) {
                    if brushFirst {
                        Text("TEETH FIRST, PLEASE!").font(.pixel(11))
                            .padding(.horizontal, 8).padding(.vertical, 4).pixelPanel(Color(hex: "FFF3B0"))
                            .fixedSize().offset(y: -19).allowsHitTesting(false)
                            .accessibilityIdentifier("brush.first")
                    }
                }
            }
            HStack(spacing: 8) {
                ForEach(DrawerKind.allCases) { kind in
                    Button { openDrawer(kind) } label: { Text(kind.title).frame(maxWidth: .infinity) }
                        .buttonStyle(PixelButtonStyle(fill: kind.color, compact: true))
                        .opacity(brushFirst ? 0.5 : 1)
                        .accessibilityIdentifier("open.\(kind.rawValue)")
                }
            }
        }
    }

    /// Opens the brushing screen. It follows the real brush when one is connected or running.
    private func startBrushing() {
        drawer = nil
        if inMuseum {
            motionTask?.cancel()
            inMuseum = false
            traveling = false
            pose = PetPose()
        }
        brushing = true
    }

    // MARK: Brushing first

    /// If it's time to brush, the pet asks for that and shows the button. True when it did.
    private func askToBrushFirst() -> Bool {
        brushFirst = store.mustBrushFirst
        guard brushFirst else { return false }
        speak(.brushPrompt)
        run(.shake)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) { brushNudge = true }
        Task {
            try? await Task.sleep(for: .seconds(0.22))
            withAnimation(.spring(response: 0.3, dampingFraction: 0.3)) { brushNudge = false }
        }
        return true
    }

    // MARK: Drawers

    /// Opens a drawer; the pet asks for food (if it hasn't eaten in a while) or to be dressed.
    private func openDrawer(_ kind: DrawerKind) {
        guard !askToBrushFirst() else { return }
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
            // Foods we have first, then ones we've had (faded), then the rest as silhouettes.
            let have = Set(store.pantry.map(\.item.id))
            let missing = store.catalog.items(in: .food).filter { !have.contains($0.id) }
                .sorted { store.isDiscovered($0) && !store.isDiscovered($1) }
            return ItemDrawer(kind: kind, tab: .constant(.food),
                              entries: store.pantry.map { DrawerEntry(item: $0.item, badge: "x\($0.count)") }
                                + missing.map { DrawerEntry(item: $0, locked: true, discovered: store.isDiscovered($0)) },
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
                              entries: store.tricks.map { trick in
                                  // Laser Eyes waits, faded, for an evening brushing once it's used up.
                                  let empty = trick.motion == "laser" && store.laserLeft <= 0
                                  return DrawerEntry(item: trick, badge: empty ? "BRUSH" : nil, locked: empty, discovered: empty)
                              }
                                + store.catalog.items(in: .action).filter { !store.isUnlocked($0) }.map { DrawerEntry(item: $0, locked: true) },
                              emptyText: "No tricks yet.\nBrush to unlock some!",
                              counter: "\(store.tricks.count)/\(store.catalog.items(in: .action).count)",
                              liftedID: liftedID,
                              onClose: close, onTap: perform,
                              onDrag: dragFromDrawer, onDrop: dropFromDrawer, onCancel: cancelDrag,
                              onLocked: { store.isUnlocked($0) ? say(Self.laserEmpty) : speak(.locked) })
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
                if store.state.rainbowTummy {
                    rainbowBite()
                } else if store.fullness < 1 {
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

    // MARK: Rainbow tummy

    /// The pet grew a bit more.
    private func rainbowBite() {
        let left = store.rules.rainbowTummyMeals - store.state.rainbowBites
        if petFrame != .zero {
            for i in 0..<3 { burst(i == 1 ? .star : .sparkle, at: CGPoint(x: petFrame.midX + CGFloat(i - 1) * petFrame.width * 0.5, y: petFrame.minY + 20)) }
        }
        guard store.petScale > 1 else { return }
        Sounds.shared.play(.boing)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        guard left > 0 else { return }
        say(left == 1 ? "One more bite..." : ["I'm growing!", "Bigger! More!", "I feel HUGE!", "Where did the ceiling go?"][max(0, 5 - left) % 4])
    }

    /// Too big for the room: up through the roof, and there it is, standing on the Earth.
    private func becomeGiant() {
        guard !giant else { return }
        if piano { closePiano() }
        if detecting { stopDetecting() }
        laserOffIfOn()
        traveling = true
        drawer = nil
        Task {
            try? await Task.sleep(for: .seconds(0.7))
            Sounds.shared.play(.boom)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.easeIn(duration: 0.35)) { giant = true }
        }
    }

    private func smallAgain() {
        store.finishGiant()
        withAnimation(.easeOut(duration: 0.4)) { giant = false }
        traveling = false
        run(.bounce)
        say("I'm small again!")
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
            speak(store.mood == .angry && !store.mustBrushFirst ? .cleanFirst : .refusePoop)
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
        guard !traveling else { return }
        switch store.perform(trick.id) {
        case .performed:
            say(Lines.trick(trick))
            Sounds.shared.play(named: trick.sound)
            if trick.motion == "detector" {
                run(.detector)
                startDetecting()
            } else if trick.motion == "piano" {
                openPiano()
            } else if trick.motion == "art" {
                laserOffIfOn()
                if detecting { stopDetecting() }
                withAnimation(.easeInOut(duration: 0.3)) { drawer = nil; art = true }
            } else if trick.motion == "laser" {
                run(.laser)
                if detecting { stopDetecting() }
                withAnimation(.spring(duration: 0.3)) { laserOn = true }
                // Ships come to be blasted right away.
                if ships == nil { nextShips = .now + 0.8 }
            } else if trick.motion == "rocket" {
                if store.state.inSpace, store.state.onMoon {
                    // Off the Moon and back up into space.
                    run(.spin)
                    flames()
                    withAnimation(.easeInOut(duration: 0.8)) { store.leaveMoon() }
                } else if store.state.inSpace {
                    // Already up there: a little boost.
                    run(.spin)
                    flames()
                } else {
                    blastOff()
                }
            } else if trick.motion == "dance" {
                run(.dance)
                cheer()
                if petFrame != .zero {
                    burst(.note, at: CGPoint(x: petFrame.midX - 24, y: petFrame.minY + 8))
                    Task {
                        try? await Task.sleep(for: .seconds(0.35))
                        if petFrame != .zero { burst(.note, at: CGPoint(x: petFrame.midX + 24, y: petFrame.minY + 4)) }
                        try? await Task.sleep(for: .seconds(0.45))
                        if petFrame != .zero { burst(.sparkle, at: CGPoint(x: petFrame.midX, y: petFrame.minY)) }
                    }
                }
            } else {
                let motion = PetMotion(rawValue: trick.motion ?? "") ?? .jump
                run(motion)
                if motion.kungFu != nil, !floatingInSpace, petFrame != .zero {
                    strikeDummy(motion)
                } else if petFrame != .zero {
                    // Kung fu: the hit lands out by the paw or foot; everything else sparkles overhead.
                    let kungFuHit = PetMotion(rawValue: trick.motion ?? "")?.kungFu != nil
                    burst(.sparkle, at: kungFuHit ? CGPoint(x: petFrame.maxX + 6, y: petFrame.midY + petFrame.height * 0.2)
                                                  : CGPoint(x: petFrame.midX, y: petFrame.minY))
                }
            }
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .recharging:
            say(Self.laserEmpty)
        case .angry:
            speak(.notUntilClean)
            run(.shake)
        case .locked:
            break
        }
    }

    /// Flames and smoke under the pet.
    private func flames() {
        guard petFrame != .zero else { return }
        let base = CGPoint(x: petFrame.midX, y: petFrame.maxY)
        Task {
            for i in 0..<6 {
                burst(i % 2 == 0 ? .flame : .puff, at: CGPoint(x: base.x + CGFloat.random(in: -20...20), y: base.y))
                try? await Task.sleep(for: .seconds(0.12))
            }
        }
    }

    /// Rocket: blasts off the top of the screen, the room turns into space, and the pet drifts down into
    /// view to float there. It stays (saved) until BACK TO EARTH.
    private func blastOff() {
        if piano { closePiano() }
        guard petFrame != .zero else { return }
        stopPurring(silently: true)
        traveling = true
        flames()
        let s = max(petFrame.width, 100), far = -max(s * 7, 1400)
        motionTask?.cancel()
        motionTask = Task {
            await play([.init(pose: PetPose(y: s * 0.05, scaleX: 1.2, scaleY: 0.75), duration: 0.25),
                        .init(pose: PetPose(y: far, scaleX: 0.85, scaleY: 1.2), duration: 0.9)])
            withAnimation(.easeInOut(duration: 0.7)) { store.setInSpace(true) }
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation(.easeOut(duration: 1.6)) { pose = PetPose() }
            try? await Task.sleep(for: .seconds(1.6))
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            withAnimation { traveling = false }
        }
    }

    /// Back down: dives out the bottom, the room comes back, and the pet drops in from the top and lands.
    private func returnToEarth() {
        guard !traveling else { return }
        stopPurring(silently: true)
        traveling = true
        Sounds.shared.play(named: "whoosh")
        let s = max(petFrame.width, 100), far = max(s * 7, 1400)
        motionTask?.cancel()
        motionTask = Task {
            await play([.init(pose: PetPose(y: -s * 0.15, scaleX: 0.9, scaleY: 1.1), duration: 0.25),
                        .init(pose: PetPose(y: far, scaleX: 0.85, scaleY: 1.2), duration: 0.8)])
            withAnimation(.easeInOut(duration: 0.6)) { store.setInSpace(false) }
            pose = PetPose(y: -far)
            try? await Task.sleep(for: .seconds(0.4))
            await play([.init(pose: PetPose(y: -s * 0.1, scaleX: 0.9, scaleY: 1.15), duration: 0.75),
                        .init(pose: PetPose(scaleX: 1.25, scaleY: 0.75), duration: 0.1)])
            if petFrame != .zero { burst(.puff, at: CGPoint(x: petFrame.midX, y: petFrame.maxY)) }
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            await play([.init(pose: PetPose(), duration: 0.25)])
            traveling = false
        }
    }

    // MARK: Tractor

    /// Every so often the tractor drives by (not in space, and not over an open gift).
    private func maybeSendTractor(now: Date = .now) {
        guard now >= nextTractor else { return }
        nextTractor = now + .random(in: store.rules.tractorEvery)
        guard tractor == nil, !store.state.inSpace, !inMuseum, !art, !giant, rewards == nil else { return }
        // Some break down on the way and blow up: on one side of the pet or the other, where it can be seen.
        tractor = TractorTrip(boomAt: Double.random(in: 0..<1) < store.rules.tractorBoomChance ? (Bool.random() ? 3.2 : 7.5) : nil)
    }

    /// The bang makes the pet jump (unless it's busy).
    private func startled() {
        guard !purring, !piano, !traveling, held == nil, kungFu == nil else { return }
        run(.jump)
    }

    // MARK: Moon

    /// Floating weightless in space (not standing on the Moon).
    private var floatingInSpace: Bool { store.state.inSpace && !store.state.onMoon }

    /// Tapped the moon: zoom off toward it, then drift down gently onto the surface (low gravity).
    private func flyToMoon() {
        if piano { closePiano() }
        guard !traveling, store.state.inSpace, !store.state.onMoon, petFrame != .zero else { return }
        stopPurring(silently: true)
        traveling = true
        laserOffIfOn()
        Sounds.shared.play(.whoosh)
        let s = max(petFrame.width, 100), far = max(s * 7, 1400)
        motionTask?.cancel()
        motionTask = Task {
            // Up and away to the top right, where the moon is, shrinking into the distance.
            await play([.init(pose: PetPose(y: s * 0.05, scaleX: 1.15, scaleY: 0.85), duration: 0.2),
                        .init(pose: PetPose(x: s * 1.2, y: -s * 2.6, scaleX: 0.15, scaleY: 0.15), duration: 0.8)])
            withAnimation(.easeInOut(duration: 0.7)) { store.landOnMoon() }
            pose = PetPose(y: -far)
            try? await Task.sleep(for: .seconds(0.5))
            // Low gravity: a slow float down, a soft landing in a puff of moon dust, and a floaty little hop.
            await play([.init(pose: PetPose(y: -s * 0.05), duration: 1.6),
                        .init(pose: PetPose(scaleX: 1.15, scaleY: 0.88), duration: 0.12)])
            if petFrame != .zero { burst(.puff, at: CGPoint(x: petFrame.midX, y: petFrame.maxY)) }
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            await play([.init(pose: PetPose(y: -s * 0.35), duration: 0.6), .init(pose: PetPose(), duration: 0.7)])
            withAnimation { traveling = false }
        }
    }

    private func openMoonGift() {
        guard let rock = store.openMoonGift() else { return }
        Sounds.shared.play(.pop)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation { moonReveal = rock }
    }

    private func laserOffIfOn() { if laserOn { laserOff() } }

    // MARK: Museum

    /// The pet's pose standing tiny at the museum's door.
    private var atEntrance: PetPose {
        PetPose(x: entranceFrame.midX - petFrame.midX, y: entranceFrame.maxY - 22 - petFrame.maxY, scaleX: 0.14, scaleY: 0.14)
    }

    /// The pet shrinks, hops over to the entrance, and goes in.
    private func enterMuseum() {
        guard !traveling, !inMuseum, rewards == nil, moonReveal == nil, petFrame != .zero, !askToBrushFirst() else { return }
        if piano { closePiano() }
        if detecting { stopDetecting() }
        laserOffIfOn()
        stopPurring(silently: true)
        traveling = true
        drawer = nil
        kungFu = nil
        Sounds.shared.play(.whoosh)
        motionTask?.cancel()
        motionTask = Task {
            // With a drawer closing, the pet is still stepping forward.
            await play([.init(pose: PetPose(scaleX: 1.2, scaleY: 0.75), duration: 0.18),
                        .init(pose: PetPose(y: -30, scaleX: 0.5, scaleY: 0.5), duration: 0.25),
                        .init(pose: atEntrance, duration: 0.45)])
            guard !Task.isCancelled else { return }
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            withAnimation(.easeInOut(duration: 0.3)) { inMuseum = true }
        }
    }

    /// Out of the door and back to full size.
    private func leaveMuseum() {
        guard inMuseum else { return }
        Sounds.shared.play(.whoosh)
        motionTask?.cancel()
        pose = atEntrance
        withAnimation(.easeInOut(duration: 0.3)) { inMuseum = false }
        motionTask = Task {
            try? await Task.sleep(for: .seconds(0.3))
            await play([.init(pose: PetPose(y: -20, scaleX: 0.6, scaleY: 0.6), duration: 0.4),
                        .init(pose: PetPose(scaleX: 1.2, scaleY: 0.8), duration: 0.2),
                        .init(pose: PetPose(), duration: 0.2)])
            guard !Task.isCancelled else { return }
            traveling = false
        }
    }

    // MARK: Hidden gems

    /// A gemstone turns up at `point` if `spot` has one today (and isn't already showing one).
    private func dropGem(_ spot: GemSpot, at point: CGPoint, falls: CGFloat = 0) {
        guard store.gemWaiting(at: spot), !looseGems.contains(where: { $0.spot == spot }),
              let rock = store.pickGem(skipping: Set(looseGems.map(\.rock.id))) else { return }
        looseGems.append(LooseGem(rock: rock, spot: spot, at: point, falls: falls))
        Sounds.shared.play(.pop, volume: 0.8)
        burst(.sparkle, at: point)
    }

    private func pickUp(_ g: LooseGem) {
        guard looseGems.contains(where: { $0.id == g.id }) else { return }
        looseGems.removeAll { $0.id == g.id }
        store.collectGem(g.rock.id, from: g.spot)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Sounds.shared.play(.pop)
        withAnimation { moonReveal = g.rock }
    }

    private func tractorGem(at point: CGPoint) {
        guard Double.random(in: 0..<1) < store.rules.gemTractorChance else { return }
        dropGem(.tractor, at: CGPoint(x: min(max(point.x, 40), max(lastSize.width - 40, 40)), y: point.y - 12), falls: 80)
    }

    // MARK: Treasure detector

    private func startDetecting() {
        laserOffIfOn()
        if piano { closePiano() }
        treasureSpot = store.treasureBuried ? buriedSpot(in: lastSize) : nil
        withAnimation(.spring(duration: 0.3)) { drawer = nil; detecting = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            guard detecting else { return }
            say(treasureSpot == nil ? "No treasure now. Brush to bury more!" : "Drag around to find treasure!")
        }
    }

    private func stopDetecting() {
        withAnimation(.spring(duration: 0.3)) { detecting = false; detectorAt = nil; treasureSpot = nil }
    }

    /// Somewhere in the room clear of the pet, the top bar and the buttons.
    private func buriedSpot(in size: CGSize) -> CGPoint {
        let w = max(size.width, 300), h = max(size.height, 500)
        var p = CGPoint(x: w * 0.2, y: h * 0.62)
        for _ in 0..<30 {
            p = CGPoint(x: .random(in: w * 0.12...w * 0.88), y: .random(in: h * 0.3...h * 0.68))
            if !petFrame.insetBy(dx: -40, dy: -40).contains(p) { break }
        }
        return p
    }

    private func digUp(at spot: CGPoint) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Sounds.shared.play(.pop)
        burst(.puff, at: spot)
        burst(.sparkle, at: CGPoint(x: spot.x + 18, y: spot.y - 14))
        stopDetecting()
        guard let found = store.digUpTreasure() else { return }
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation { moonReveal = found }
        }
    }

    // MARK: Piano

    private func openPiano() {
        laserOffIfOn()
        if detecting { stopDetecting() }
        Sounds.shared.hush(true)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { drawer = nil; piano = true }
    }

    private func closePiano() {
        Sounds.shared.hush(false)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { piano = false }
    }

    /// The pet bops along and a note floats up for every key.
    private func pianoNote(_ note: String) {
        guard petFrame != .zero else { return }
        burst(.note, at: CGPoint(x: petFrame.midX + .random(in: -petFrame.width * 0.35...petFrame.width * 0.35),
                                 y: petFrame.minY + .random(in: 0...petFrame.height * 0.2)))
        run(.piano)
    }

    private func pianoSong(_ song: Song) {
        say("*BRAVO!*")
        Sounds.shared.play(.boing)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        run(.jump)
        guard petFrame != .zero else { return }
        // Out of the toy piano.
        let h = petFrame.height * 0.62
        dropGem(.piano, at: CGPoint(x: max(petFrame.minX - 10, h * 0.55), y: petFrame.maxY - 16), falls: h)
        for i in 0..<6 {
            let a = Double(i) / 6 * 2 * .pi
            burst(i.isMultiple(of: 2) ? .star : .note,
                  at: CGPoint(x: petFrame.midX + cos(a) * petFrame.width * 0.6, y: petFrame.midY + sin(a) * petFrame.height * 0.5))
        }
    }

    // MARK: Kung fu dummy

    /// Brings out the training dummy (if it isn't out) and lands the strike on it as the paw or foot connects.
    private func strikeDummy(_ motion: PetMotion) {
        dummyTask?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { dummyShown = true }
        let impact: Double = motion == .flyingKick ? 0.5 : motion == .palm ? 0.25 : 0.22
        let high = motion == .palm
        dummyTask = Task {
            try? await Task.sleep(for: .seconds(impact))
            guard !Task.isCancelled, petFrame != .zero else { return }
            dummyHit = .now
            burst(.sparkle, at: CGPoint(x: petFrame.maxX + 8,
                                        y: high ? petFrame.midY + petFrame.height * 0.12 : petFrame.maxY - petFrame.height * 0.28))
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            dummyStrikes += 1
            if dummyStrikes >= store.rules.gemDummyStrikes {
                dummyStrikes = 0
                // Knocked loose: drops at the dummy's foot.
                dropGem(.dummy, at: CGPoint(x: min(petFrame.maxX + 40, lastSize.width - 30), y: petFrame.maxY - 14), falls: petFrame.height * 0.6)
            }
            // Put away a while after the last strike.
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.3)) { dummyShown = false }
        }
    }

    // MARK: Secret debug knock

    /// Debug builds: tapping the pet in a rhythm, 5 fast taps, a pause, a tap, a pause, a tap
    /// (ta-ta-ta-ta-ta ... ta ... ta), shows or hides the debug menu.
    private func secretTap(at now: Date = .now) {
        #if DEBUG
        petTaps.append(now)
        petTaps = Array(petTaps.suffix(7))
        guard Self.isSecretKnock(petTaps) else { return }
        petTaps = []
        withAnimation { debugShown.toggle() }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        say(debugShown ? "*DEBUG ON*" : "*DEBUG OFF*")
        #endif
    }

    /// The last 7 taps: 5 fast (under 0.45 s apart), then a 0.6-1.8 s pause before each of the last two.
    static func isSecretKnock(_ taps: [Date]) -> Bool {
        guard taps.count == 7 else { return false }
        let gaps = zip(taps.dropFirst(), taps).map { $0.timeIntervalSince($1) }
        return gaps.prefix(4).allSatisfy { $0 < 0.45 } && gaps.suffix(2).allSatisfy { (0.6...1.8).contains($0) }
    }

    // MARK: Laser

    private static let laserEmpty = "Laser is empty! Brush your teeth to charge it."

    /// On and able to fire: nothing is covering the scene.
    private var laserRunning: Bool {
        laserOn && drawer == nil && rewards == nil && moonReveal == nil && !traveling && !brushing && scenePhase == .active
    }

    /// The pet's eyes, from its pixel grid (fitted by height, 22 wide, eyes on rows ~8-9), following its motion.
    private var eyes: [CGPoint] {
        let px = petFrame.height / CGFloat(Panda.height)
        let ox = petFrame.minX + (petFrame.width - px * CGFloat(Panda.width)) / 2 + pose.x
        let eyeY = petFrame.minY + 9.5 * px + pose.y
        return [CGPoint(x: ox + 6.5 * px, y: eyeY), CGPoint(x: ox + 15.5 * px, y: eyeY)]
    }

    /// Zaps from both eyes to `point`: burns a hole there and blows up any ship the beam crosses.
    private func fireLaser(at point: CGPoint) {
        guard laserOn, petFrame != .zero else { return }
        let from = eyes
        laser.zap(from: from, to: point)
        laserZaps += 1
        if laserZaps >= laserGemAfter { dropGem(.laser, at: point) }
        Sounds.shared.play(.laser)
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        if let wave = ships { blast(wave, wave.hit(beamFrom: from, to: point, at: Date.timeIntervalSinceReferenceDate)) }
    }

    /// Laser off: the eyes go back to normal and the holes close up.
    private func laserOff() {
        withAnimation(.easeOut(duration: 0.4)) {
            laserOn = false
            ships = nil
        }
        laser.clear()
        laserZaps = 0
        laserGemAfter = .random(in: store.rules.gemLaserZaps)
        looseGems.removeAll { $0.spot == .laser }
    }

    // MARK: Ships

    @State private var lastSize: CGSize = .zero

    /// In space, now and then a wave of alien ships swoops in.
    /// With Laser Eyes on, waves of ships keep coming (anywhere): a new one shortly after each is cleared or leaves.
    private func maybeSendShips(size: CGSize, now: Date = .now) {
        if let wave = ships, wave.finished(at: now.timeIntervalSinceReferenceDate) {
            ships = nil
            nextShips = now + store.rules.shipsGap
        }
        guard laserOn, now >= nextShips, ships == nil, !traveling, rewards == nil, size != .zero else { return }
        ships = ShipWave(size: size)
        shipsShot = 0
        Sounds.shared.play(.whoosh)
    }

    /// Ships the laser hit blow up.
    private func blast(_ wave: ShipWave, _ booms: [CGPoint]) {
        guard !booms.isEmpty else { return }
        shipsShot += booms.count
        Sounds.shared.play(.boom)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        if wave.cleared {
            say("*ALL \(wave.ships.count) SHIPS BLASTED!*")
            if petFrame != .zero { burst(.star, at: CGPoint(x: petFrame.midX, y: petFrame.minY)) }
            if let last = booms.last { dropGem(.ships, at: last) }
        }
    }

    // MARK: Alien

    /// In space, every so often an alien flies over in its saucer and beams down a candy.
    private func maybeSendAlien(now: Date = .now) {
        guard now >= nextAlien else { return }
        nextAlien = now + .random(in: store.rules.alienEvery)
        guard alien == nil, store.state.inSpace, !traveling, rewards == nil, petFrame != .zero,
              let candy = store.rules.alienCandies.compactMap({ store.catalog[$0] }).randomElement() else { return }
        alien = AlienTrip(candy: candy)
        Sounds.shared.play(.whoosh)
    }

    /// The candy reached the pet: it goes into the pantry.
    private func alienGift(_ candy: Item) {
        guard store.state.inSpace else { return }
        store.receiveAlienCandy(candy.id)
        Sounds.shared.play(.pop)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        say("*\(candy.name.uppercased()) FROM AN ALIEN!*")
        burst(.heart, at: CGPoint(x: petFrame.midX, y: petFrame.minY))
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
        guard !traveling else { return }
        motionTask?.cancel()
        kungFu = motion.kungFu
        motionTask = Task {
            await play(motion.steps(size: max(petFrame.width, 100)))
            if !Task.isCancelled { pose = PetPose(); kungFu = nil }
        }
    }

    /// Animates the pet through steps, one after another.
    private func play(_ steps: [PetMotion.Step]) async {
        for step in steps {
            if Task.isCancelled { return }
            if step.duration == 0 { pose = step.pose; continue }
            withAnimation(.easeInOut(duration: step.duration)) { pose = step.pose }
            try? await Task.sleep(for: .seconds(step.duration))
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
            Button("Rainbow tummy") { store.debugRainbowTummy() }
            Button("Charge laser") { store.debugChargeLaser() }
            Button("Lock tricks again") { store.debugLockTricks() }
            Button("Hide this menu (tap the pet: 5 fast, ta, ta)") { debugShown = false }
            Button("Tractor now") { nextTractor = .distantPast; maybeSendTractor() }
            Button("Alien now (in space)") { nextAlien = .distantPast; maybeSendAlien() }
            Button(ble.simulating ? "Simulated brush: turn OFF" : "Simulated brush: turn ON") { ble.simulate(!ble.simulating) }
            Button("Reset game", role: .destructive) { store.reset() }
        } label: {
            Image(systemName: "ladybug").font(.pixel(16)).padding(8).pixelPanel()
        }
        .accessibilityIdentifier("ladybug")
        .accessibilityLabel("ladybug")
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
        // Teeth come before everything else: cleaning up and food too.
        if store.mustBrushFirst { return .brushPrompt }
        switch store.mood {
        case .angry: return .poopAngry
        case .uneasy: return .poopUneasy
        default: return store.isHungry ? .hungry : .brushPrompt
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
