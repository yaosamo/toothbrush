import SwiftUI
import UIKit

/// Where the little panda is in the museum, moved every frame by the pad.
@MainActor
@Observable
final class MuseumWalk {
    let layout: MuseumLayout
    private(set) var feet: CGPoint
    /// Changes only when the panda passes a table, so it's drawn behind or in front of it.
    private(set) var depth: Double
    private(set) var near: Exhibit?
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

    init(layout: MuseumLayout) {
        self.layout = layout
        feet = layout.entrance
        depth = layout.entrance.y
        zone = Int(layout.entrance.y / Self.zoneHeight)
    }

    var walking: Bool { push != .zero }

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
        guard walking else { return }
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
        let z = Double(layout.tables.map(\.frame.maxY).filter { $0 <= to.y + 4 }.max() ?? 0) + 0.5
        if z != depth { depth = z }
        let zn = Int(to.y / Self.zoneHeight)
        if zn != zone { zone = zn }
        let e = layout.exhibit(near: to)
        if e != near { near = e }
        if push.dy > 0, layout.atDoor(to) { push = .zero; onExit() }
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

/// The museum: the panda, small now, walks between tables holding every moon rock, treasure, gem, fossil and shell.
/// Pad to walk, LOOK (or tap a piece) for a close-up, out through the door or the X to leave.
struct MuseumView: View {
    let mood: PetMood
    let onLeave: () -> Void

    @Environment(GameStore.self) private var store
    @State private var walk: MuseumWalk
    @State private var closeUp: MoonRock?

    init(exhibits: [Exhibit], mood: PetMood, onLeave: @escaping () -> Void) {
        self.mood = mood
        self.onLeave = onLeave
        _walk = State(initialValue: MuseumWalk(layout: MuseumLayout(exhibits: exhibits)))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // The hall is clipped but still takes taps outside its frame, so the bars sit on top of it.
                topBar.zIndex(1)
                GeometryReader { g in
                    MuseumHall(walk: walk, mood: mood, reach: g.size.height + 170, onTap: look)
                        .modifier(MuseumCamera(walk: walk, view: g.size))
                }
                .background(Color(hex: "241A2C"))
                .clipped()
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
            walk.onExit = onLeave
            walk.start()
        }
        .onDisappear { walk.stop() }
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
            Text("\(store.collection.count)/\(store.exhibits.count)").font(.pixel(18))
                .padding(.horizontal, 10).frame(height: 40).pixelPanel()
                .accessibilityIdentifier("museum.count")
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 14)
        .overlay { Text("MUSEUM").font(.pixel(22)).foregroundStyle(Color(hex: "F0CC6A")).padding(.bottom, 8) }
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
    /// Only tables this near the panda are drawn: the hall is long, and the rest are off screen.
    let reach: CGFloat
    let onTap: (Exhibit) -> Void

    var body: some View {
        let layout = walk.layout, here = (CGFloat(walk.zone) + 0.5) * MuseumWalk.zoneHeight
        ZStack(alignment: .topLeading) {
            MuseumRoom(layout: layout).zIndex(-1)
            ForEach(layout.tables.filter { abs($0.frame.midY - here) < reach }) { t in
                MuseumTable(table: t, nearID: t.slots.contains { $0.id == walk.near?.id } ? walk.near?.id : nil, onTap: onTap)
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

/// A wooden table with a velvet top and a cushion per slot. Missing pieces are a "?".
private struct MuseumTable: View {
    let table: MuseumLayout.Table
    let nearID: String?
    let onTap: (Exhibit) -> Void

    private static let velvet: [Exhibit.Wing: String] = [.moon: "3A4A8C", .treasure: "8C2438", .gems: "5A2C82",
                                                       .fossils: "4E6B3A", .shells: "1E6E8C"]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(table.slots) { e in slot(e).frame(maxWidth: .infinity) }
            }
            .padding(.horizontal, 4)
            .frame(height: 50)
            .background(Rectangle().fill(Color(hex: Self.velvet[table.wing] ?? "5A2C82")))
            .overlay(Rectangle().strokeBorder(Color(hex: "C89A3C"), lineWidth: 3))
            // The front, with its brass plate.
            Text(table.wing.title).font(.pixel(11)).foregroundStyle(Color.ink)
                .padding(.horizontal, 5).padding(.vertical, 2)
                .background(Rectangle().fill(Color(hex: "F0CC6A")))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Rectangle().fill(Color(hex: "8A5630")))
                .overlay(alignment: .top) { Rectangle().fill(Color(hex: "5E3A20")).frame(height: 4) }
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
                MoonRockView(rock: rock, size: 30).offset(y: -11)
            } else {
                Text("?").font(.pixel(18)).foregroundStyle(Color.white.opacity(0.55)).offset(y: -20)
            }
        }
        .frame(width: 34, height: 50, alignment: .bottom)
        .overlay {
            if e.id == nearID { Rectangle().strokeBorder(Color(hex: "FFE36A"), lineWidth: 3).padding(.vertical, 3) }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap(e) }
        .accessibilityElement()
        .accessibilityLabel(e.rock?.name ?? "Not found yet")
        .accessibilityIdentifier(e.rock == nil ? "museum.empty.\(e.id)" : "museum.slot.\(e.id)")
    }
}

/// The hall: a red wall with paintings of the game's places, marble floor, carpet, and the door.
private struct MuseumRoom: View {
    let layout: MuseumLayout

    var body: some View {
        let w = layout.size.width, wall = MuseumLayout.wallHeight
        ZStack(alignment: .topLeading) {
            Canvas { c, size in
                func fill(_ r: CGRect, _ hex: String) { c.fill(Path(r), with: .color(Color(hex: hex))) }
                // Marble floor.
                let tile: CGFloat = 26
                for (j, y) in stride(from: wall, to: size.height, by: tile).enumerated() {
                    for (i, x) in stride(from: 0, to: w, by: tile).enumerated() {
                        fill(CGRect(x: x, y: y, width: tile, height: tile), (i + j) % 2 == 0 ? "EFE6D2" : "DDD0B6")
                    }
                }
                // Carpet from the door to the far wall.
                fill(CGRect(x: w / 2 - 29, y: wall + 10, width: 58, height: size.height), "D8A83C")
                fill(CGRect(x: w / 2 - 25, y: wall + 14, width: 50, height: size.height), "B8303C")
                // Wall, with stripes, a gold rail and a wooden skirting.
                fill(CGRect(x: 0, y: 0, width: w, height: wall), "7A2C40")
                for x in stride(from: 0, to: w, by: 32) { fill(CGRect(x: x, y: 0, width: 16, height: wall), "843449") }
                fill(CGRect(x: 0, y: wall - 22, width: w, height: 4), "D8A83C")
                fill(CGRect(x: 0, y: wall - 18, width: w, height: 18), "6A4226")
                fill(CGRect(x: 0, y: wall - 3, width: w, height: 3), "1B1B2A")
                // Pillars.
                for x in [CGFloat(4), w - 30] {
                    fill(CGRect(x: x, y: 0, width: 26, height: wall + 8), "1B1B2A")
                    fill(CGRect(x: x + 3, y: 0, width: 20, height: wall + 5), "F4EEE0")
                    fill(CGRect(x: x + 8, y: 12, width: 3, height: wall - 20), "CFC4AC")
                    fill(CGRect(x: x + 15, y: 12, width: 3, height: wall - 20), "CFC4AC")
                }
                // The way out: a bright doormat.
                let mat = CGRect(x: w / 2 - MuseumLayout.doorHalfWidth, y: size.height - 24, width: MuseumLayout.doorHalfWidth * 2, height: 24)
                fill(mat, "1B1B2A")
                fill(mat.insetBy(dx: 3, dy: 3), "FFE7A8")
            }
            Text("EXIT").font(.pixel(13))
                .frame(width: MuseumLayout.doorHalfWidth * 2, height: 24)
                .offset(x: w / 2 - MuseumLayout.doorHalfWidth, y: layout.size.height - 24)
            painting(x: 46) { Image("bg_beach").interpolation(.none).resizable().scaledToFill() }
            painting(x: 136) { Image("bg_temple").interpolation(.none).resizable().scaledToFill() }
            painting(x: w - 46 - 74) { Image("bg_forest").interpolation(.none).resizable().scaledToFill() }
            painting(x: w - 136 - 74) { Image("bg_underwater").interpolation(.none).resizable().scaledToFill() }
            // The portrait in the middle.
            PixelSprite(rows: Panda.headHappy, palette: Panda.palette)
                .padding(6).frame(width: 68, height: 62)
                .background(Color(hex: "9AD8F2"))
                .overlay(Rectangle().stroke(Color(hex: "F0CC6A"), lineWidth: 5))
                .overlay(Rectangle().inset(by: -3).stroke(Color.ink, lineWidth: 2))
                .offset(x: w / 2 - 34, y: 28)
        }
        .frame(width: w, height: layout.size.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func painting(x: CGFloat, @ViewBuilder _ picture: () -> some View) -> some View {
        picture()
            .frame(width: 74, height: 48).clipped()
            .overlay(Rectangle().stroke(Color(hex: "D8A83C"), lineWidth: 5))
            .overlay(Rectangle().inset(by: -3).stroke(Color.ink, lineWidth: 2))
            .offset(x: x, y: 36)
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
                    Text("NEW!").font(.pixel(11)).foregroundStyle(.white)
                        .padding(.horizontal, 4).padding(.vertical, 2)
                        .background(Rectangle().fill(Color(hex: "E83A2A")))
                        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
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
