import SwiftUI
import UIKit

/// Where the little panda is in the museum, moved every frame by the pad.
@MainActor
@Observable
final class MuseumWalk {
    /// The part of the museum the panda is in.
    private(set) var layout: MuseumLayout
    /// Between rooms: the view fades out and in, and nothing moves.
    private(set) var passing = false
    private(set) var nearDoor: Exhibit.Wing?
    private(set) var feet: CGPoint
    /// Changes only when the panda passes a table, so it's drawn behind or in front of it.
    private(set) var depth: Double
    private(set) var near: Exhibit?
    /// Found pieces close enough to the panda to spin in 3D as it walks past.
    private(set) var spinIDs: Set<String> = []
    static let spinRadius: CGFloat = 150
    /// Which stretch of the hall the panda is in. Changes rarely, so tables can come and go with it.
    private(set) var zone: Int
    static let zoneHeight: CGFloat = 160
    /// Flips with every step, for the waddle.
    private(set) var step = 0
    private(set) var facingAway = false
    /// Where the pad is pushed: a direction of length 0...1.
    var push = CGVector.zero
    @ObservationIgnored var onExit: () -> Void = {}

    static let speed: CGFloat = 190
    /// Even the quickest tap on the pad walks this long: one clear step.
    static let shortestStep: TimeInterval = 0.2

    @ObservationIgnored private var link: CADisplayLink?
    @ObservationIgnored private var walked: CGFloat = 0
    /// How long the pad has been pushed, and whether it was let go before a whole step was taken.
    @ObservationIgnored private var pushedFor: TimeInterval = 0
    @ObservationIgnored private var finishingStep = false

    private let lobby: MuseumLayout
    private let rooms: [Exhibit.Wing: MuseumLayout]

    init(exhibits: [Exhibit]) {
        let layout = MuseumLayout.lobby(exhibits)
        lobby = layout
        rooms = Dictionary(uniqueKeysWithValues: Exhibit.Wing.allCases.map { ($0, .room($0, exhibits)) })
        self.layout = layout
        feet = layout.entrance
        depth = layout.entrance.y
        zone = Int(layout.entrance.y / Self.zoneHeight)
    }

    var walking: Bool { push != .zero }

    /// Through a door, with a quick fade. Going in, a held pad keeps walking; coming out it has to be pressed again,
    /// so holding down doesn't run straight on out of the museum.
    func go(to room: Exhibit.Wing?) {
        guard !passing, room != layout.room else { return }
        passing = true
        if room == nil { push = .zero }
        Task {
            try? await Task.sleep(for: .seconds(0.22))
            place(in: room)
            try? await Task.sleep(for: .seconds(0.06))
            passing = false
        }
    }

    /// Puts the panda in a room, just inside its door, or back in the lobby in front of the door it came out of.
    func place(in room: Exhibit.Wing?) {
        let from = layout.room
        layout = room.flatMap { rooms[$0] } ?? lobby
        feet = room == nil ? from.map(layout.outside) ?? layout.entrance : layout.entrance
        facingAway = room != nil
        look()
    }

    /// Works out what depends on where the panda is.
    private func look() {
        let z = Double(layout.tables.map(\.frame.maxY).filter { $0 <= feet.y + 4 }.max() ?? 0) + 0.5
        if z != depth { depth = z }
        let zn = Int(feet.y / Self.zoneHeight)
        if zn != zone { zone = zn }
        let e = layout.exhibit(near: feet)
        if e != near { near = e }
        var nearby: Set<String> = []
        let r2 = Self.spinRadius * Self.spinRadius
        for t in layout.tables {
            let dy = (t.frame.minY + 25) - feet.y
            if dy * dy > r2 { continue }
            for (i, slot) in t.slots.enumerated() where slot.rock != nil {
                let dx = t.slotX(i) - feet.x
                if dx * dx + dy * dy <= r2 { nearby.insert(slot.id) }
            }
        }
        if nearby != spinIDs { spinIDs = nearby }
        let d = layout.door(near: feet)?.wing
        if d != nearDoor { nearDoor = d }
    }

    /// The pad was pressed, slid to another direction, or let go (zero).
    func steer(_ v: CGVector) {
        if v != .zero {
            if !walking || finishingStep { pushedFor = 0 }
            finishingStep = false
            push = v
        } else if walking, pushedFor < Self.shortestStep {
            finishingStep = true
        } else {
            push = .zero
        }
    }

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: Proxy(self), selector: #selector(Proxy.tick))
        l.add(to: .main, forMode: .common)
        link = l
    }

    func stop() {
        link?.invalidate()
        link = nil
        push = .zero
    }

    func advance(_ dt: TimeInterval) {
        guard walking, !passing else { return }
        pushedFor += dt
        defer {
            if finishingStep, pushedFor >= Self.shortestStep { finishingStep = false; push = .zero }
        }
        let d = CGFloat(min(dt, 0.05)) * Self.speed
        let to = layout.walk(from: feet, by: CGVector(dx: push.dx * d, dy: push.dy * d))
        let away = push.dy < -0.5
        if away != facingAway { facingAway = away }
        walked += hypot(to.x - feet.x, to.y - feet.y)
        if to != feet { feet = to }
        let s = Int(walked / 18)
        if s != step { step = s }
        look()
        if push.dy > 0, layout.atDoor(to) {
            if layout.room == nil { push = .zero; onExit() } else { go(to: nil) }
        } else if push.dy < 0, let door = layout.door(entering: to) {
            go(to: door.wing)
        }
    }

    /// Keeps the display link from holding on to the walk.
    private final class Proxy: NSObject {
        weak var walk: MuseumWalk?
        init(_ w: MuseumWalk) { walk = w }
        @objc func tick(_ link: CADisplayLink) {
            MainActor.assumeIsolated {
                guard let walk else { link.invalidate(); return }
                walk.advance(link.targetTimestamp - link.timestamp)
            }
        }
    }
}

/// The museum: the panda, small now, walks from the lobby into a room for each kind of piece, with tables holding every moon rock, treasure, gem, fossil and shell.
/// Pad to walk, LOOK (or tap a piece) for a close-up, out through the door or the X to leave.
struct MuseumView: View {
    let mood: PetMood
    let onLeave: () -> Void

    @Environment(GameStore.self) private var store
    @State private var walk: MuseumWalk
    @State private var closeUp: MoonRock?
    /// What was new when the panda came in: marked on the tables for the whole visit.
    @State private var fresh: Set<String> = []

    init(exhibits: [Exhibit], mood: PetMood, onLeave: @escaping () -> Void) {
        self.mood = mood
        self.onLeave = onLeave
        _walk = State(initialValue: MuseumWalk(exhibits: exhibits))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // The hall is clipped but still takes taps outside its frame, so the bars sit on top of it.
                topBar.zIndex(1)
                GeometryReader { g in
                    MuseumHall(walk: walk, mood: mood, fresh: fresh, reach: g.size.height + 170, onTap: look)
                        .modifier(MuseumCamera(walk: walk, view: g.size))
                }
                .background(Color(hex: "241A2C"))
                .clipped()
                .overlay { Color.black.opacity(walk.passing ? 1 : 0).animation(.easeInOut(duration: 0.18), value: walk.passing) }
                .contentShape(Rectangle())
                controls.zIndex(1)
            }
            if let rock = closeUp {
                MoonRockReveal(rock: rock, closeUp: true) { withAnimation { closeUp = nil } }
                    .transition(.opacity)
            }
        }
        .foregroundStyle(Color.ink)
        .background(Color(hex: "241A2C").ignoresSafeArea())
        .onAppear {
            fresh = store.newPieces
            walk.onExit = onLeave
            walk.start()
        }
        .onDisappear { walk.stop() }
        .onChange(of: walk.layout.room) { _, room in
            Sounds.shared.setHomeTrack(.museumTrack(for: room))
            if let room { store.visitRoom(room) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("museum")
    }

    private func look(_ e: Exhibit) {
        guard let rock = e.rock else { return }
        walk.push = .zero
        Sounds.shared.play(.pop)
        withAnimation { closeUp = rock }
    }

    private var topBar: some View {
        HStack {
            Button(action: onLeave) {
                Image(systemName: "xmark").font(.system(size: 16, weight: .black))
                    .frame(width: 40, height: 40).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("museum.close")
            Spacer()
            let here = store.exhibits.filter { walk.layout.room == nil || $0.wing == walk.layout.room }
            Text("\(here.count { $0.rock != nil })/\(here.count)").font(.pixel(18))
                .padding(.horizontal, 10).frame(height: 40).pixelPanel()
                .accessibilityIdentifier("museum.count")
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 14)
        .overlay {
            Text(walk.layout.room?.roomName ?? "MUSEUM").font(.pixel(walk.layout.room == nil ? 22 : 17))
                .foregroundStyle(Color(hex: "F0CC6A")).padding(.bottom, 8)
                .accessibilityIdentifier("museum.room")
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            plaque
            HStack {
                WalkPad { walk.steer($0) }
                Spacer()
                let found = walk.near?.rock != nil
                Button { if let e = walk.near { look(e) } } label: {
                    Text("LOOK").font(.pixel(20)).frame(width: 88, height: 88)
                        .background(Circle().fill(found ? Color.accent : Color(hex: "B8B0A4")))
                        .overlay(Circle().stroke(Color.ink, lineWidth: 4))
                        .background(Circle().fill(Color.ink).offset(x: 4, y: 5))
                        .opacity(found ? 1 : 0.55)
                }
                .buttonStyle(.plain)
                .disabled(!found)
                .accessibilityIdentifier("museum.look")
            }
            .padding(.horizontal, 22)
        }
        .padding(.top, 14).padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                Color.paper
                Rectangle().fill(Color(hex: "C89A3C")).frame(height: 8)
                Rectangle().fill(Color.ink).frame(height: 3)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    /// What the panda is standing at.
    private var plaque: some View {
        let e = walk.near
        return VStack(spacing: 4) {
            if let rock = e?.rock {
                Text(rock.name).font(.pixel(17))
                Text(rock.rarity.rawValue.uppercased()).font(.pixel(11)).foregroundStyle(.white)
                    .padding(.horizontal, 5).padding(.vertical, 2)
                    .background(Rectangle().fill(rock.rarity.color))
            } else if let e {
                Text("???").font(.pixel(17))
                Text(e.wing.hint).font(.pixel(11)).opacity(0.7)
            } else if let door = walk.layout.doors.first(where: { $0.wing == walk.nearDoor }) {
                Text(door.wing.roomName).font(.pixel(17))
                Text("\(door.found) of \(door.total) found").font(.pixel(11)).opacity(0.7)
            } else if walk.layout.room == nil {
                Text("Walk into a room").font(.pixel(14)).opacity(0.6)
            } else {
                Text("Walk up to a table").font(.pixel(14)).opacity(0.6)
            }
        }
        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, minHeight: 46, maxHeight: 46)
        .padding(.horizontal, 10)
        .pixelPanel(.white)
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("museum.plaque")
    }
}

/// Shifts the hall so the panda stays in view. On its own so walking doesn't redraw the tables.
private struct MuseumCamera: ViewModifier {
    let walk: MuseumWalk
    let view: CGSize
    func body(content: Content) -> some View {
        let c = walk.layout.camera(for: walk.feet, view: view)
        content.offset(x: -c.x, y: -c.y)
    }
}

/// Everything inside the museum, laid out by `MuseumLayout`.
private struct MuseumHall: View {
    let walk: MuseumWalk
    let mood: PetMood
    let fresh: Set<String>
    @Environment(GameStore.self) private var store
    /// Only tables this near the panda are drawn: the hall is long, and the rest are off screen.
    let reach: CGFloat
    let onTap: (Exhibit) -> Void

    var body: some View {
        let layout = walk.layout, here = (CGFloat(walk.zone) + 0.5) * MuseumWalk.zoneHeight
        ZStack(alignment: .topLeading) {
            MuseumRoom(layout: layout).zIndex(-1)
            if let room = layout.room { MuseumAmbience(room: room, size: layout.size).zIndex(-0.5) }
            ForEach(layout.doors) { d in
                MuseumDoor(door: d, near: walk.nearDoor == d.wing, news: store.roomsWithNews.contains(d.wing)) { walk.go(to: d.wing) }
                    .frame(width: 76, height: MuseumLayout.wall)
                    .offset(x: d.x - 38)
                    .zIndex(-0.5)
            }
            ForEach(layout.tables.filter { abs($0.frame.midY - here) < reach }) { t in
                MuseumTable(table: t,
                            nearID: t.slots.contains { $0.id == walk.near?.id } ? walk.near?.id : nil,
                            spinningIDs: Set(t.slots.map(\.id)).intersection(walk.spinIDs),
                            fresh: fresh, onTap: onTap)
                    .frame(width: t.frame.width, height: t.frame.height)
                    .offset(x: t.frame.minX, y: t.frame.minY)
                    .zIndex(Double(t.frame.maxY))
            }
            MuseumPanda(walk: walk, mood: mood).zIndex(walk.depth)
        }
        .frame(width: layout.size.width, height: layout.size.height, alignment: .topLeading)
    }
}

/// The pet, shrunk, in whatever it's wearing. Waddles as it walks.
private struct MuseumPanda: View {
    static let size: CGFloat = 70
    let walk: MuseumWalk
    let mood: PetMood
    @Environment(GameStore.self) private var store

    var body: some View {
        let tilt: Double = walk.walking ? (walk.step % 2 == 0 ? 6 : -6) : 0
        PetView(mood: mood,
                headgear: store.equipped(.headgear), shirt: store.equipped(.shirt),
                bottoms: store.equipped(.bottoms), accessory: store.equipped(.accessory),
                facingAway: walk.facingAway,
                fullness: store.fullness)
            .frame(width: Self.size, height: Self.size)
            .background(alignment: .bottom) {
                Ellipse().fill(Color.ink.opacity(0.25)).frame(width: 46, height: 12).offset(y: 5)
            }
            .rotationEffect(.degrees(tilt), anchor: .bottom)
            .offset(y: walk.walking && walk.step % 2 == 0 ? -3 : 0)
            .animation(.easeInOut(duration: 0.1), value: tilt)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityIdentifier("museum.panda")
            .accessibilityValue(Text(verbatim: "\(Int(walk.feet.x)),\(Int(walk.feet.y))"))
            .offset(x: walk.feet.x - Self.size / 2, y: walk.feet.y - Self.size)
    }
}

/// A table in its room's style, with a cushion per slot. Missing pieces are a "?".
private struct MuseumTable: View {
    let table: MuseumLayout.Table
    let nearID: String?
    let spinningIDs: Set<String>
    let fresh: Set<String>
    let onTap: (Exhibit) -> Void

    var body: some View {
        let style = RoomStyle.of(table.wing)
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(table.slots) { e in slot(e).frame(maxWidth: .infinity) }
            }
            .padding(.horizontal, 4)
            .frame(height: 50)
            .background(Rectangle().fill(Color(hex: style.velvet)))
            .overlay(Rectangle().strokeBorder(Color(hex: style.trim), lineWidth: 3))
            // The front, with its brass plate.
            Text(table.wing.title).font(.pixel(11)).foregroundStyle(Color.ink)
                .padding(.horizontal, 5).padding(.vertical, 2)
                .background(Rectangle().fill(Color(hex: "F0CC6A")))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Rectangle().fill(Color(hex: style.table)))
                .overlay(alignment: .top) { Rectangle().fill(Color(hex: style.tableDark)).frame(height: 4) }
        }
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
    }

    private func slot(_ e: Exhibit) -> some View {
        ZStack(alignment: .bottom) {
            // The cushion.
            Rectangle().fill(Color(hex: "FFF6E0").opacity(e.rock == nil ? 0.35 : 1))
                .frame(width: 30, height: 11)
                .overlay(Rectangle().stroke(Color.ink.opacity(e.rock == nil ? 0.4 : 1), lineWidth: 2))
                .offset(y: -5)
            if let rock = e.rock {
                let isMoon = MoonRockStack.hasStack(rock.id)
                SpinningMuseumPiece(rock: rock, size: isMoon ? 50 : 42, spinning: spinningIDs.contains(e.id))
                    .offset(y: isMoon ? -4 : -7)
            } else {
                Text("?").font(.pixel(18)).foregroundStyle(Color.white.opacity(0.55)).offset(y: -20)
            }
        }
        .frame(width: 34, height: 50, alignment: .bottom)
        .overlay {
            if e.id == nearID { Rectangle().strokeBorder(Color(hex: "FFE36A"), lineWidth: 3).padding(.vertical, 3) }
        }
        .overlay(alignment: .top) {
            if let rock = e.rock, fresh.contains(rock.id) { NewBadge(size: 8).offset(y: -9) }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap(e) }
        .accessibilityElement()
        .accessibilityLabel(e.rock?.name ?? "Not found yet")
        .accessibilityIdentifier(e.rock == nil ? "museum.empty.\(e.id)" : "museum.slot.\(e.id)")
    }
}

/// A D-pad: press an arrow to walk (a tap is one step, holding keeps going), or slide to change direction.
/// Between two arrows is diagonal.
struct WalkPad: View {
    let onPush: (CGVector) -> Void
    @State private var push = CGVector.zero

    private static let size: CGFloat = 136, arm: CGFloat = 46

    var body: some View {
        ZStack {
            cross(inset: 0).fill(Color.ink).offset(x: 4, y: 5)
            cross(inset: 0).fill(Color.ink)
            cross(inset: 4).fill(Color(hex: "4A4A5E"))
            arrow("arrowtriangle.up.fill", 0, -1)
            arrow("arrowtriangle.down.fill", 0, 1)
            arrow("arrowtriangle.left.fill", -1, 0)
            arrow("arrowtriangle.right.fill", 1, 0)
        }
        .frame(width: Self.size, height: Self.size)
        // Plain touches rather than a drag gesture, so it reacts the moment it's pressed.
        .overlay { PadTouches { set($0.map(Self.direction) ?? .zero) }.padding(-14) }
        .accessibilityElement()
        .accessibilityLabel("Walk")
        .accessibilityIdentifier("museum.pad")
    }

    /// The nearest of 8 directions, or none right in the middle. Anywhere on an arrow's arm is straight.
    static func direction(_ v: CGVector) -> CGVector {
        guard hypot(v.dx, v.dy) > 10 else { return .zero }
        if abs(v.dy) <= arm / 2, abs(v.dx) > arm / 2 { return CGVector(dx: v.dx < 0 ? -1 : 1, dy: 0) }
        if abs(v.dx) <= arm / 2, abs(v.dy) > arm / 2 { return CGVector(dx: 0, dy: v.dy < 0 ? -1 : 1) }
        let a = (atan2(v.dy, v.dx) / (.pi / 4)).rounded() * (.pi / 4)
        // Exact zeros for straight lines.
        let x = cos(a), y = sin(a)
        return CGVector(dx: abs(x) < 0.01 ? 0 : x, dy: abs(y) < 0.01 ? 0 : y)
    }

    private func set(_ v: CGVector) {
        guard v != push else { return }
        if v != .zero { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        push = v
        onPush(v)
    }

    private func cross(inset i: CGFloat) -> Path {
        let s = Self.size, a = Self.arm
        var p = Path(CGRect(x: (s - a) / 2 + i, y: i, width: a - 2 * i, height: s - 2 * i))
        p.addRect(CGRect(x: i, y: (s - a) / 2 + i, width: s - 2 * i, height: a - 2 * i))
        return p
    }

    private func arrow(_ name: String, _ dx: CGFloat, _ dy: CGFloat) -> some View {
        let on = (dx != 0 && push.dx * dx > 0.3) || (dy != 0 && push.dy * dy > 0.3)
        return Image(systemName: name).font(.system(size: 20, weight: .black))
            .foregroundStyle(on ? Color(hex: "FFE36A") : .white)
            .offset(x: dx * 45, y: dy * 45)
    }
}

/// Reports where a finger is, from the middle of the view, from the instant it lands until it lifts (nil).
private struct PadTouches: UIViewRepresentable {
    let onTouch: (CGVector?) -> Void

    final class Pad: UIView {
        var onTouch: (CGVector?) -> Void = { _ in }
        private func report(_ touches: Set<UITouch>) {
            guard let p = touches.first?.location(in: self) else { return }
            onTouch(CGVector(dx: p.x - bounds.midX, dy: p.y - bounds.midY))
        }
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { report(touches) }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { report(touches) }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { onTouch(nil) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { onTouch(nil) }
    }

    func makeUIView(context: Context) -> Pad {
        let v = Pad()
        v.backgroundColor = .clear
        v.onTouch = onTouch
        return v
    }

    func updateUIView(_ v: Pad, context: Context) { v.onTouch = onTouch }
}

/// A red "NEW!" tag.
struct NewBadge: View {
    let size: CGFloat
    var body: some View {
        Text("NEW!").font(.pixel(size)).foregroundStyle(.white).fixedSize()
            .padding(.horizontal, size * 0.36).padding(.vertical, 2)
            .background(Rectangle().fill(Color(hex: "E83A2A")))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
    }
}

/// The little museum on the home screen: tap it and the pet shrinks and goes in.
struct MuseumEntrance: View {
    let found: Int
    let total: Int
    /// Something arrived since the last visit.
    let news: Bool
    let onTap: () -> Void

    static let width: CGFloat = 92

    private static let picture = [
        "..............KK..............",
        "............KKWWKK............",
        "..........KKWWWWWWKK..........",
        "........KKWWWWPPWWWWKK........",
        "......KKWWWWWPVVPWWWWWKK......",
        "....KKWWWWWWWPVVPWWWWWWWKK....",
        "..KKWWWWWWWWWWPPWWWWWWWWWWKK..",
        "KKKKKKKKKKKKKKKKKKKKKKKKKKKKKK",
        "KGGGGGGGGGGGGGGGGGGGGGGGGGGGGK",
        "KKKKKKKKKKKKKKKKKKKKKKKKKKKKKK",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDyDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        ".KWsKRRKWsKDDDDDDDDKWsKRRKWsK.",
        "KKKKKKKKKKKKKKKKKKKKKKKKKKKKKK",
        "KssssssssssssssssssssssssssssK",
        "KKKKKKKKKKKKKKKKKKKKKKKKKKKKKK",
    ]

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 3) {
                PixelSprite(rows: Self.picture, palette: [
                    "K": .ink, "W": Color(hex: "FFF6E0"), "s": Color(hex: "D8CDB4"), "G": Color(hex: "F2C230"),
                    "R": Color(hex: "B8505C"), "D": Color(hex: "5A2C82"), "y": Color(hex: "F2C230"),
                    "P": Color(hex: "A65CF0"), "V": Color(hex: "E2C4FF"),
                ])
                .frame(width: Self.width)
                Text("MUSEUM \(found)/\(total)").font(.pixel(11))
                    .padding(.horizontal, 5).padding(.vertical, 3)
                    .background(Rectangle().fill(Color.paper))
                    .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            }
            .overlay(alignment: .topTrailing) {
                if news {
                    NewBadge(size: 11)
                        .rotationEffect(.degrees(8))
                        .offset(x: 2, y: 2)
                        .transition(.scale)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Museum, \(found) of \(total) found")
        .accessibilityValue(news ? "new" : "")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("museum.entrance")
    }
}
