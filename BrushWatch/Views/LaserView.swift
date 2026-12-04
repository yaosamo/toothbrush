import SwiftUI

/// Laser Eyes' holes and beam, kept out of HomeView's own state so zapping only redraws these layers.
@Observable
final class LaserState {
    private(set) var holes: [BurnHole] = []
    /// The beam while it's showing (a split second per zap).
    private(set) var beam: LaserShot?

    func zap(from eyes: [CGPoint], to point: CGPoint) {
        let shot = LaserShot(from: eyes, to: point)
        beam = shot
        holes.append(BurnHole(at: point, radius: .random(in: 22...34), seed: .random(in: 1...UInt64.max)))
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.22))
            if self.beam?.id == shot.id { self.beam = nil }
        }
    }

    func clear() {
        holes = []
        beam = nil
    }
}

struct LaserShot: Identifiable {
    let id = UUID()
    let from: [CGPoint]
    let to: CGPoint
}

/// A hole burnt into the background by Laser Eyes: a ragged pixel opening onto darkness, charred and sooty around
/// the outside, with a flickering fiery rim and embers drifting up. Its pixels are worked out once, when it's made.
struct BurnHole: Identifiable {
    let id = UUID()
    let at: CGPoint
    let radius: CGFloat
    let seed: UInt64
    let made = Date.timeIntervalSinceReferenceDate

    /// The parts that never change: the dark opening, its red-hot lip, the charred ring and the soot.
    let core: Path, lip: Path, char: Path, soot: Path
    /// The burning edge's pixels (their colors flicker) and the edge at 16 angles (where embers rise from).
    let rim: [CGRect]
    let bumps: [CGFloat]

    static let cell: CGFloat = 4

    init(at: CGPoint, radius: CGFloat, seed: UInt64) {
        self.at = at
        self.radius = radius
        self.seed = seed
        var rng = SplitMix64(seed: seed)
        let bumps = (0..<16).map { _ in 0.75 + CGFloat(Double(rng.next() >> 11) / Double(1 << 53)) * 0.4 }
        self.bumps = bumps
        let cell = Self.cell
        let n = Int(radius * 1.9 / cell)
        var core = Path(), lip = Path(), char = Path(), soot = Path(), rim: [CGRect] = []
        for gy in -n...n {
            for gx in -n...n {
                let dx = CGFloat(gx) * cell, dy = CGFloat(gy) * cell
                let d = (dx * dx + dy * dy).squareRoot()
                let edge = radius * Self.edge(bumps, angle: atan2(dy, dx))
                let rect = CGRect(x: at.x + dx - cell / 2, y: at.y + dy - cell / 2, width: cell, height: cell)
                if d < edge - cell * 1.5 { core.addRect(rect) }
                else if d < edge - cell * 0.5 { lip.addRect(rect) }
                else if d < edge + cell * 0.6 { rim.append(rect) }
                else if d < edge + cell * 1.6 { char.addRect(rect) }
                else if d < edge + cell * 3, rng.next() % 100 < 55 { soot.addRect(rect) }
            }
        }
        (self.core, self.lip, self.char, self.soot, self.rim) = (core, lip, char, soot, rim)
    }

    /// The edge distance at an angle (a fraction of the radius), smoothly between the 16 bumps.
    static func edge(_ bumps: [CGFloat], angle: CGFloat) -> CGFloat {
        let f = (angle + .pi) / (2 * .pi) * CGFloat(bumps.count)
        let i = Int(f.rounded(.down)) % bumps.count
        let k = f - f.rounded(.down)
        return bumps[i] * (1 - k) + bumps[(i + 1) % bumps.count] * k
    }
}

/// All the holes, in two layers: the burnt parts (redrawn only when a hole is added), and the fire on the rims
/// and the embers (the only thing that animates). Also takes the taps that fire the laser.
struct BurnHolesLayer: View {
    let laser: LaserState
    /// Taking taps (Laser Eyes on, nothing open).
    let active: Bool
    let space: String
    let onZap: (CGPoint) -> Void

    /// The burnt edges (fire, char, soot, red lip) fade out over this long, leaving just the dark hole.
    static let fade: Double = 8

    var body: some View {
        ZStack {
            // The holes themselves never change: drawn without the clock.
            Canvas { c, _ in
                for h in laser.holes { c.fill(h.core, with: .color(Color(hex: "0B0710"))) }
            }
            .allowsHitTesting(false)
            // Only fresh holes animate (fading edges); faded ones cost nothing per frame.
            TimelineView(.periodic(from: .now, by: 0.1)) { ctx in
                let now = ctx.date.timeIntervalSinceReferenceDate
                Canvas { c, _ in
                    for h in laser.holes where now - h.made < Self.fade { drawEdges(h, in: &c, now: now) }
                }
            }
            .allowsHitTesting(false)
            if active {
                Color.clear.contentShape(Rectangle())
                    .onTapGesture(coordinateSpace: .named(space), perform: onZap)
                    .accessibilityIdentifier("laser.target")
                    .accessibilityValue("\(laser.holes.count)")
            }
        }
    }

    /// Soot, char and the red-hot lip, cooling away: fire first, the char a bit later.
    private func drawEdges(_ h: BurnHole, in c: inout GraphicsContext, now: TimeInterval) {
        let e = now - h.made
        let burnt = max(0, 1 - e / Self.fade)
        c.fill(h.soot, with: .color(Color(hex: "2A1A12").opacity(0.35 * burnt)))
        c.fill(h.char, with: .color(Color(hex: "2A1A12").opacity(0.85 * burnt)))
        c.fill(h.lip, with: .color(Color(hex: "5A1010").opacity(0.9 * burnt)))
        drawFire(h, in: &c, now: now, alpha: max(0, 1 - e / (Self.fade * 0.6)))
    }

    /// The rim flickering yellow, orange and red; a hot flash just after it's made; embers rising off the edge.
    private func drawFire(_ h: BurnHole, in c: inout GraphicsContext, now: TimeInterval, alpha: Double) {
        let tick = UInt64(now * 10)
        var yellow = Path(), orange = Path(), red = Path()
        for (i, r) in h.rim.enumerated() {
            var x = (UInt64(i) &+ tick &* 0x9E3779B97F4A7C15) ^ h.seed
            x = (x ^ (x >> 29)) &* 0xBF58476D1CE4E5B9
            switch (x >> 32) % 100 {
            case ..<30: yellow.addRect(r)
            case ..<75: orange.addRect(r)
            default: red.addRect(r)
            }
        }
        guard alpha > 0 else { return }
        c.fill(yellow, with: .color(Color(hex: "FFE25A").opacity(alpha)))
        c.fill(orange, with: .color(Color(hex: "FF8A3D").opacity(alpha)))
        c.fill(red, with: .color(Color(hex: "E83A2A").opacity(alpha)))
        let e = now - h.made
        if e < 0.3 {
            let r = h.radius * 0.8
            c.fill(Path(ellipseIn: CGRect(x: h.at.x - r, y: h.at.y - r, width: r * 2, height: r * 2)),
                   with: .color(Color(hex: "FFF3B0").opacity(1 - e / 0.3)))
        }
        for i in 0..<6 {
            let life = (e * 0.8 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
            let a = Double(i) * 2.1 + Double(h.seed % 7)
            let r = h.radius * BurnHole.edge(h.bumps, angle: CGFloat(a.truncatingRemainder(dividingBy: 2 * .pi)) - .pi)
            let x = h.at.x + CGFloat(cos(a)) * r + CGFloat(sin(life * 9 + a)) * 3
            let y = h.at.y + CGFloat(sin(a)) * r - CGFloat(life) * 26
            c.fill(Path(CGRect(x: x.rounded(), y: y.rounded(), width: 3, height: 3)),
                   with: .color(Color(hex: life < 0.5 ? "FFE25A" : "FF8A3D").opacity((1 - life) * alpha)))
        }
    }
}

/// The beam, drawn over the pet (so it comes out of the eyes).
struct LaserBeamLayer: View {
    let laser: LaserState
    var body: some View {
        if let b = laser.beam { LaserBeam(from: b.from, to: b.to).id(b.id) }
    }
}

/// The laser beam from the pet's eyes to where you tapped: two red rays with a hot white core, briefly.
struct LaserBeam: View {
    let from: [CGPoint]
    let to: CGPoint

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let wobble = CGFloat(sin(ctx.date.timeIntervalSinceReferenceDate * 60)) * 1.5
            Canvas { c, _ in
                for eye in from {
                    var p = Path()
                    p.move(to: eye)
                    p.addLine(to: to)
                    c.stroke(p, with: .color(Color(hex: "FF2A2A").opacity(0.45)), lineWidth: 12 + wobble)
                    c.stroke(p, with: .color(Color(hex: "FF4A3A")), lineWidth: 5)
                    c.stroke(p, with: .color(.white), lineWidth: 2)
                }
                c.fill(Path(ellipseIn: CGRect(x: to.x - 10, y: to.y - 10, width: 20, height: 20)), with: .color(.white.opacity(0.9)))
            }
        }
        .allowsHitTesting(false)
    }
}
