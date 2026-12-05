import SwiftUI

/// The background while the pet is in space (after the Rocket trick): a dark sky of pixel stars,
/// the moon, and the Earth's curve along the bottom. Replaces the place background until it's sent back.
struct SpaceBackground: View {
    /// Tapping the moon flies the pet there.
    var onMoonTap: (() -> Void)?

    /// Fixed star positions (fractions of the screen) and sizes, so the sky doesn't reshuffle on redraw.
    static let stars: [(x: CGFloat, y: CGFloat, size: CGFloat)] = {
        var rng = SplitMix64(seed: 7)
        func unit() -> CGFloat { CGFloat(Double(rng.next() >> 11) / Double(1 << 53)) }
        return (0..<70).map { _ in (unit(), unit() * 0.85, unit() < 0.15 ? 4 : 2) }
    }()

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                LinearGradient(colors: [Color(hex: "070718"), Color(hex: "1A1446"), Color(hex: "2A1E5C")],
                               startPoint: .top, endPoint: .bottom)
                // A few stars twinkle; the rest stay still.
                TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
                    let beat = Int(ctx.date.timeIntervalSinceReferenceDate * 2)
                    Canvas { c, _ in
                        for (i, s) in Self.stars.enumerated() {
                            let dim = (i + beat) % 9 == 0
                            c.fill(Path(CGRect(x: (s.x * w).rounded(), y: (s.y * h).rounded(), width: s.size, height: s.size)),
                                   with: .color(.white.opacity(dim ? 0.25 : 0.9)))
                        }
                    }
                }
                moon.position(x: w * 0.82, y: h * 0.235)
                PixelIconView(icon: .planet, size: 30).position(x: w * 0.16, y: h * 0.3)
                PassingStars(width: w, height: h)
                SpaceJunk(width: w, height: h)
                earth(width: w, height: h)
            }
        }
        .ignoresSafeArea()
    }

    /// The moon, gently glowing so it looks like something to tap.
    private var moon: some View {
        TimelineView(.animation(minimumInterval: 1 / 15)) { ctx in
            let glow = 0.5 + 0.5 * sin(ctx.date.timeIntervalSinceReferenceDate * 2)
            PixelIconView(icon: .moon, size: 44)
                .shadow(color: Color(hex: "FFF3B0").opacity(0.35 + 0.4 * glow), radius: 6 + 6 * glow)
        }
        .padding(18)
        .contentShape(Rectangle())
        .onTapGesture { onMoonTap?() }
        .accessibilityElement()
        .accessibilityIdentifier("moon")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onMoonTap?() }
    }

    /// The top of the Earth, far below: ocean with a few blocky continents.
    private func earth(width w: CGFloat, height h: CGFloat) -> some View {
        let r = w * 1.1
        return ZStack {
            Circle().fill(Color(hex: "3C7FD8"))
            ForEach(0..<4, id: \.self) { i in
                Rectangle().fill(Color(hex: "5CC870"))
                    .frame(width: r * [0.5, 0.35, 0.28, 0.42][i], height: r * [0.12, 0.2, 0.1, 0.14][i])
                    .offset(x: r * [-0.35, 0.3, 0.05, -0.1][i], y: r * [-0.78, -0.72, -0.9, -0.6][i])
            }
            Circle().stroke(Color.ink, lineWidth: 3)
            Circle().stroke(Color(hex: "9FD4FF").opacity(0.5), lineWidth: 10).padding(-8)
        }
        .frame(width: r * 2, height: r * 2)
        .clipShape(Circle().inset(by: -14))
        .position(x: w / 2, y: h * 0.86 + r)
    }
}

/// Weightless drift: a slow bob, sway and (optionally) a continuous spin, different per `seed`.
struct SpaceFloat: ViewModifier {
    var active: Bool
    var seed: Int = 0
    var amplitude: CGFloat = 10
    /// Degrees per second of slow tumbling; 0 sways back and forth instead.
    var spin: Double = 0

    func body(content: Content) -> some View {
        if active {
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let phase = Double(seed % 997) * 0.37
                let speed = 0.7 + Double(seed % 5) * 0.08
                content
                    .rotationEffect(.degrees(spin != 0 ? (t * spin).truncatingRemainder(dividingBy: 360) : sin(t * 0.6 * speed + phase) * 6))
                    .offset(x: CGFloat(sin(t * 0.45 * speed + phase * 1.7)) * amplitude * 0.6,
                            y: CGFloat(sin(t * speed + phase)) * amplitude)
            }
        } else {
            content
        }
    }
}

extension View {
    func spaceFloat(_ active: Bool, seed: Int = 0, amplitude: CGFloat = 10, spin: Double = 0) -> some View {
        modifier(SpaceFloat(active: active, seed: seed, amplitude: amplitude, spin: spin))
    }
}

/// Stars streaming past (the pet drifting through space): small streaks sliding right to left on a loop.
struct PassingStars: View {
    let width: CGFloat, height: CGFloat
    private static let streaks: [(y: CGFloat, speed: Double, phase: Double, len: CGFloat)] = {
        var rng = SplitMix64(seed: 21)
        func unit() -> Double { Double(rng.next() >> 11) / Double(1 << 53) }
        return (0..<14).map { _ in (CGFloat(unit() * 0.8), 0.05 + unit() * 0.12, unit(), 6 + CGFloat(unit()) * 18) }
    }()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            Canvas { c, _ in
                for s in Self.streaks {
                    let p = (t * s.speed + s.phase).truncatingRemainder(dividingBy: 1)
                    let x = (width + 60) * (1 - p) - 30
                    let y = (s.y * height).rounded()
                    // A bright head with a fading tail behind it (to the right).
                    c.fill(Path(CGRect(x: x.rounded(), y: y, width: 3, height: 3)), with: .color(.white))
                    c.fill(Path(CGRect(x: (x + 3).rounded(), y: y + 1, width: s.len, height: 1)),
                           with: .linearGradient(Gradient(colors: [.white.opacity(0.7), .clear]),
                                                 startPoint: CGPoint(x: x + 3, y: y), endPoint: CGPoint(x: x + 3 + s.len, y: y)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// A Sputnik and a solar-panel satellite drifting slowly across the sky, tumbling, on long loops.
struct SpaceJunk: View {
    let width: CGFloat, height: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            ZStack {
                drifter(SpaceArt.sputnik, size: 54, t: t, period: 38, phase: 0.1, y: 0.22, dy: 0.12, spin: 14, leftward: true)
                drifter(SpaceArt.satellite, size: 70, t: t, period: 52, phase: 0.6, y: 0.5, dy: -0.1, spin: -8, leftward: false)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func drifter(_ rows: [String], size: CGFloat, t: Double, period: Double, phase: Double,
                         y: CGFloat, dy: CGFloat, spin: Double, leftward: Bool) -> some View {
        let p = CGFloat((t / period + phase).truncatingRemainder(dividingBy: 1))
        let x = leftward ? (width + size * 2) * (1 - p) - size : (width + size * 2) * p - size
        return PixelSprite(rows: rows, palette: SpaceArt.palette)
            .frame(width: size, height: size)
            .rotationEffect(.degrees((t * spin).truncatingRemainder(dividingBy: 360)))
            .position(x: x, y: height * (y + dy * p))
    }
}

/// Pixel art for space: Sputnik, a satellite and the alien's flying saucer.
enum SpaceArt {
    static let palette: [Character: Color] = [
        "K": Color(hex: "1F1A26"), "G": Color(hex: "B8BECC"), "W": Color(hex: "F0F4FA"), "D": Color(hex: "7E8E8E"),
        "A": Color(hex: "C8CCD6"), "Y": Color(hex: "F2C230"), "O": Color(hex: "FF8A3D"), "C": Color(hex: "4682DC"),
        "c": Color(hex: "6EAAFA"), "L": Color(hex: "AAE6FF"), "g": Color(hex: "6ED26E"), "E": .white,
        "Z": Color(hex: "14101A"), "R": Color(hex: "E84A5A"), "p": Color(hex: "1E5A28"),
    ]

    static let sputnik = [
        "......................",
        "..............KKKK....",
        "............KKGGGGKK..",
        "...........KGGWWGGGGK.",
        "...........KGWGGGGGGK.",
        "AAA.......KGGGGGGGGGGK",
        "...AAAA...KGGGGGGGGGDK",
        ".......AAAKGGGGGGGGDDK",
        "...........KGGGGGGDDK.",
        "...........AKKDDDDKK..",
        ".....AAAAAA...KKKK....",
        ".AAAA.......AAA.......",
        "..........AA.A........",
        "........AA..A.........",
        "......AA...A..........",
        "....AA....A...........",
    ]

    static let satellite = [
        "..........Y...........",
        ".........KYK..........",
        "KKKKKKK..KYK..KKKKKKK.",
        "KCcCcCK.KKKKK.KCcCcCK.",
        "KcCcCcKKKYYYKKKcCcCcK.",
        "KCcCcCKAKYOYKAKCcCcCK.",
        "KcCcCcKKKYYYKKKcCcCcK.",
        "KCcCcCK.KKKKK.KCcCcCK.",
        "KKKKKKK...K...KKKKKKK.",
        "..........K...........",
    ]

    /// The saucer; `lights` cycles which rim lights are lit.
    static func ufo(lights: Int) -> [String] {
        let rim = Array("KGGYGGRGGYGGRGGYGGRGGYGGGK")
        let lit = String(rim.enumerated().map { i, ch in
            (ch == "Y" || ch == "R") && (i / 3 + lights) % 2 == 0 ? "G" : ch
        })
        return [
            "..........KKKKKK..........",
            "........KKLLLLLLKK........",
            ".......KLLLgggLLWLK.......",
            "......KLLLgEggEgLLLK......",
            "......KLLgZEggZEgLLK......",
            "......KLLgggggggLLLK......",
            "...KKKKKKKggpggKKKKKKKK...",
            "..KGGGGGGGGGGGGGGGGGGGGK..",
            ".KGWWGGGGGGGGGGGGGGGGGGGK.",
            lit,
            "KDDDDDDDDDDDDDDDDDDDDDDDDK",
            ".KKDDDDDDDDDDDDDDDDDDDDKK.",
            "...KKKKDDDDDDDDDDDDKKKK...",
            "......KKKKKKKKKKKKKK......",
        ]
    }
}

/// An alien in a flying saucer: swoops in over the pet, beams a candy down to it, waves off and zooms away.
struct AlienVisit: View {
    /// Where to hover over (the top of the pet), and the screen width.
    let target: CGPoint
    let width: CGFloat
    let candy: Item
    var size: CGFloat = 110
    /// Called when the candy reaches the pet.
    let onGift: () -> Void
    let onDone: () -> Void

    private static let arrive = 1.6, beamDown = 1.4, hold = 0.6, leave = 1.2
    private static var total: Double { arrive + beamDown + hold + leave }
    @State private var start = Date.now
    @State private var fromLeft = Bool.random()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let e = ctx.date.timeIntervalSince(start)
            let h = size * 14 / 26
            let hover = CGPoint(x: target.x, y: max(h, target.y - 150))
            let ufo = position(e, hover: hover)
            let beaming = e > Self.arrive && e < Self.arrive + Self.beamDown + Self.hold * 0.5
            ZStack {
                if beaming {
                    let beamP = min(1, (e - Self.arrive) / 0.25)
                    beam(from: CGPoint(x: ufo.x, y: ufo.y + h * 0.35), to: target, progress: beamP, t: e)
                    let drop = min(1, max(0, (e - Self.arrive - 0.2) / (Self.beamDown - 0.2)))
                    if drop < 1 {
                        ItemIcon(item: candy, size: 34)
                            .rotationEffect(.degrees(e * 120))
                            .position(x: ufo.x, y: ufo.y + h * 0.5 + (target.y - ufo.y - h * 0.5) * drop)
                    }
                }
                PixelSprite(rows: SpaceArt.ufo(lights: Int(e * 6)), palette: SpaceArt.palette)
                    .frame(width: size, height: h)
                    .rotationEffect(.degrees(tilt(e)))
                    .position(ufo)
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityIdentifier("alien")
        .onAppear {
            start = .now
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.arrive + Self.beamDown, execute: onGift)
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.total + 0.1, execute: onDone)
        }
    }

    private func position(_ e: Double, hover: CGPoint) -> CGPoint {
        let bob = CGFloat(sin(e * 3)) * 5
        let side: CGFloat = fromLeft ? -size : width + size
        if e < Self.arrive {
            // Swoop in on an arc and ease to a stop.
            let p = CGFloat(easeOut(e / Self.arrive))
            return CGPoint(x: side + (hover.x - side) * p, y: hover.y - 120 * (1 - p) * (1 - p) + bob)
        }
        let leaveAt = Self.arrive + Self.beamDown + Self.hold
        if e < leaveAt { return CGPoint(x: hover.x, y: hover.y + bob) }
        // Zoom off up and away to the other side.
        let p = CGFloat(min(1, (e - leaveAt) / Self.leave))
        let away: CGFloat = fromLeft ? width + size * 1.5 : -size * 1.5
        return CGPoint(x: hover.x + (away - hover.x) * p * p, y: hover.y - 260 * p * p + bob)
    }

    private func tilt(_ e: Double) -> Double {
        let dir: Double = fromLeft ? 1 : -1
        if e < Self.arrive { return dir * 14 * (1 - easeOut(e / Self.arrive)) }
        if e > Self.arrive + Self.beamDown + Self.hold { return -dir * 18 }
        return sin(e * 2) * 3
    }

    private func easeOut(_ x: Double) -> Double { 1 - pow(1 - min(1, max(0, x)), 3) }

    /// A widening cone of shimmering light from the saucer down to the pet.
    private func beam(from top: CGPoint, to bottom: CGPoint, progress: Double, t: Double) -> some View {
        let len = (bottom.y - top.y) * progress
        return Canvas { c, _ in
            var cone = Path()
            cone.move(to: CGPoint(x: top.x - 12, y: top.y))
            cone.addLine(to: CGPoint(x: top.x + 12, y: top.y))
            cone.addLine(to: CGPoint(x: top.x + 46, y: top.y + len))
            cone.addLine(to: CGPoint(x: top.x - 46, y: top.y + len))
            cone.closeSubpath()
            c.fill(cone, with: .linearGradient(Gradient(colors: [Color(hex: "B8FFB0").opacity(0.75), Color(hex: "B8FFB0").opacity(0.15)]),
                                               startPoint: top, endPoint: CGPoint(x: top.x, y: top.y + len)))
            // Bands of light sliding down the beam.
            for i in 0..<4 {
                let f = (t * 1.5 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                let y = top.y + len * f
                let half = 12 + 34 * f
                c.fill(Path(CGRect(x: top.x - half, y: y, width: half * 2, height: 2)), with: .color(.white.opacity(0.5 * (1 - f))))
            }
        }
    }
}

/// Standing on the Moon: grey cratered ground, a black starry sky and the Earth hanging in the distance.
struct MoonSurfaceBackground: View {
    /// Where the ground starts, as a fraction of the screen height (the rooms' floor line).
    var horizon: CGFloat = 0.53

    private static let craters: [(x: CGFloat, y: CGFloat, r: CGFloat)] = {
        var rng = SplitMix64(seed: 11)
        func unit() -> CGFloat { CGFloat(Double(rng.next() >> 11) / Double(1 << 53)) }
        // Smaller (further away) near the horizon, bigger near the bottom.
        return (0..<9).map { _ in let y = unit(); return (unit(), y, 0.04 + y * 0.12 + unit() * 0.03) }
    }()

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                LinearGradient(colors: [Color(hex: "05050F"), Color(hex: "0F0C26")], startPoint: .top, endPoint: .bottom)
                Canvas { c, _ in
                    for s in SpaceBackground.stars where s.y < horizon {
                        c.fill(Path(CGRect(x: (s.x * w).rounded(), y: (s.y * h).rounded(), width: s.size, height: s.size)),
                               with: .color(.white.opacity(0.85)))
                    }
                }
                earth(r: w * 0.16).position(x: w * 0.28, y: h * 0.28)
                ground(width: w, height: h)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement()
        .accessibilityIdentifier("moon.surface")
    }

    /// The Earth, seen from the Moon: blue and green with a white cloud, lit from the right.
    private func earth(r: CGFloat) -> some View {
        ZStack {
            Circle().fill(Color(hex: "3C7FD8"))
            Rectangle().fill(Color(hex: "5CC870")).frame(width: r * 0.8, height: r * 0.45).offset(x: -r * 0.25, y: -r * 0.35)
            Rectangle().fill(Color(hex: "5CC870")).frame(width: r * 0.5, height: r * 0.7).offset(x: r * 0.35, y: r * 0.25)
            Rectangle().fill(Color.white.opacity(0.9)).frame(width: r * 0.9, height: r * 0.16).offset(x: r * 0.1, y: r * 0.02)
            // Night side.
            Circle().fill(Color.black.opacity(0.45)).offset(x: -r * 0.9)
        }
        .frame(width: r * 2, height: r * 2)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.ink, lineWidth: 3))
        .background(Circle().fill(Color(hex: "9FD4FF").opacity(0.35)).padding(-8))
    }

    /// Pixel ground: a bumpy horizon, speckled grey dust and craters with a shadowed far rim and a lit near rim.
    private func ground(width w: CGFloat, height h: CGFloat) -> some View {
        Canvas { c, _ in
            let cell: CGFloat = 6
            let top = h * horizon
            var rng = SplitMix64(seed: 5)
            let cols = Int(w / cell) + 1, rows = Int((h - top) / cell) + 8
            for gx in 0..<cols {
                let x = CGFloat(gx) * cell
                let bump = (sin(Double(gx) * 0.21) * 1.5 + sin(Double(gx) * 0.07 + 1) * 2).rounded()
                for gy in 0..<rows {
                    let y = top + (CGFloat(gy) + CGFloat(bump) - 3) * cell
                    guard y >= top - 5 * cell else { continue }
                    let fy = (y - top) / (h - top)  // 0 at the horizon, 1 at the bottom
                    let speck = rng.next() % 100
                    var color = gy < 2 ? "C9C9D4" : speck < 12 ? "9898A6" : speck < 20 ? "B9B9C6" : "ABABB8"
                    for k in Self.craters {
                        let cx = k.x * w, cy = top + 12 + k.y * (h - top - 40)
                        let rx = k.r * w, ry = rx * (0.35 + fy * 0.25)
                        let d = pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2)
                        if d < 0.6 { color = "8A8A98" } else if d < 1 { color = y < cy ? "6E6E7C" : "D6D6E0" }
                    }
                    c.fill(Path(CGRect(x: x, y: y, width: cell + 0.5, height: cell + 0.5)), with: .color(Color(hex: color)))
                }
            }
        }
    }
}

/// The museum shelf of moon rocks, always on screen once there's one: a slot per rock, empty ones dotted.
struct MuseumShelf: View {
    let rocks: [MoonRock]
    /// Spots on the shelf (how many rocks there are to find).
    var slots = 1
    /// The rock just placed: it bounces in.
    var newest: String?
    let onTap: (MoonRock) -> Void

    /// Spots per shelf; more pieces wrap onto another shelf below.
    static let perShelf = 10

    var body: some View {
        let n = max(slots, rocks.count)
        let cell: CGFloat = n > 8 ? 26 : 34
        let shelves = (n + Self.perShelf - 1) / Self.perShelf
        VStack(spacing: 2) {
            ForEach(0..<shelves, id: \.self) { r in
                shelf(Array(r * Self.perShelf..<min(n, (r + 1) * Self.perShelf)), cell: cell)
            }
        }
        .fixedSize()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("shelf")
    }

    private func shelf(_ spots: [Int], cell: CGFloat) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(spots, id: \.self) { i in
                    ZStack {
                        if i < rocks.count {
                            let rock = rocks[i]
                            MoonRockView(rock: rock, size: cell - 6)
                                .transition(.scale(scale: 0.1).combined(with: .opacity))
                                .id(rock.id + (rock.id == newest ? "-new" : ""))
                                .onTapGesture { onTap(rock) }
                                .accessibilityElement()
                                .accessibilityIdentifier("shelf.\(rock.id)")
                        } else {
                            Rectangle().strokeBorder(Color.ink.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                                .frame(width: cell - 8, height: cell - 12)
                        }
                    }
                    .frame(width: cell, height: cell - 2, alignment: .bottom)
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 4)
            // A pale backing board so the shelf reads on any background, even space.
            .background(Color(hex: "FFF6E0").opacity(0.8))
            // The plank and its two brackets.
            Rectangle().fill(Color(hex: "A86A3A"))
                .frame(height: 7)
                .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            HStack {
                Rectangle().fill(Color(hex: "7A4A26")).frame(width: 6, height: 8)
                Spacer()
                Rectangle().fill(Color(hex: "7A4A26")).frame(width: 6, height: 8)
            }
            .padding(.horizontal, 22)
        }
    }
}

/// A moon rock shown big: when the moon gift opens ("Put on shelf"), or up close from the shelf (it slowly turns
/// in the light; tap it to spin it, tap outside or Back to put it back).
struct MoonRockReveal: View {
    let rock: MoonRock
    var closeUp = false
    let onPlace: () -> Void
    @State private var shown = false
    @State private var spins = 0.0

    var body: some View {
        ZStack {
            Color.black.opacity(shown ? 0.5 : 0).ignoresSafeArea()
                .onTapGesture { if closeUp { onPlace() } }
            VStack(spacing: 14) {
                Text(rock.isGem ? (closeUp ? "GEMSTONE" : "GEMSTONE!") : rock.isTreasure ? (closeUp ? "DUG UP" : "TREASURE!") : (closeUp ? "FROM THE MOON" : "MOON ROCK!")).font(.pixel(closeUp ? 20 : 26))
                let big: CGFloat = closeUp ? 190 : 120
                TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    MoonRockView(rock: rock, size: big)
                        .offset(y: CGFloat(sin(t * 2)) * 5)
                        // Up close it turns slowly, catching the light.
                        .rotation3DEffect(.degrees(closeUp ? sin(t * 0.8) * 28 + spins : 0), axis: (x: 0, y: 1, z: 0))
                        .background(
                            Circle().fill(rock.rarity.color.opacity(0.35)).frame(width: big * 1.4, height: big * 1.4)
                                .scaleEffect(1 + 0.06 * sin(t * 3))
                        )
                }
                .frame(width: big * 1.5, height: big * 1.4)
                .contentShape(Rectangle())
                .onTapGesture {
                    guard closeUp else { return }
                    withAnimation(.easeOut(duration: 0.9)) { spins += 360 }
                    Sounds.shared.play(.pop)
                }
                .accessibilityIdentifier(closeUp ? "rock.closeup" : "rock.reveal")
                Text(rock.name).font(.pixel(20))
                Text(rock.rarity.rawValue.uppercased()).font(.pixel(12)).foregroundStyle(.white)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Rectangle().fill(rock.rarity.color))
                Button(closeUp ? "Back" : "Put on shelf", action: onPlace).buttonStyle(PixelButtonStyle())
                    .accessibilityIdentifier(closeUp ? "rock.close" : "moon.place")
            }
            .padding(20)
            .pixelPanel(Color(hex: "E6E4F4"))
            .padding(22)
            .scaleEffect(shown ? 1 : 0.6)
            .opacity(shown ? 1 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: shown)
        }
        .foregroundStyle(Color.ink)
        .onAppear { shown = true }
    }
}
