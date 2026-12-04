import SwiftUI

/// A hole burnt into the background by the Laser Eyes trick.
struct BurnHole: Identifiable {
    let id = UUID()
    let at: CGPoint
    let radius: CGFloat
    let seed: UInt64
    let made = Date.now
}

/// A burnt hole: a ragged pixel opening onto darkness, rimmed with flickering fire, charred around the outside,
/// with embers drifting up off the edge.
struct BurnHoleView: View {
    let hole: BurnHole
    /// Size of one "pixel" of the hole, to match the game's pixel art.
    var cell: CGFloat = 4

    /// Ragged outline: how far the edge reaches at each of 16 angles (fractions of the radius), fixed per hole.
    private var bumps: [CGFloat] {
        var rng = SplitMix64(seed: hole.seed)
        return (0..<16).map { _ in 0.75 + CGFloat(Double(rng.next() >> 11) / Double(1 << 53)) * 0.4 }
    }

    var body: some View {
        let bumps = self.bumps
        let span = hole.radius * 1.9
        TimelineView(.periodic(from: .now, by: 0.1)) { ctx in
            let e = ctx.date.timeIntervalSince(hole.made)
            let tick = Int(ctx.date.timeIntervalSinceReferenceDate * 10)
            // Burns open quickly, then stays.
            let grow = min(1, 0.3 + e / 0.35)
            Canvas { c, size in
                let mid = CGPoint(x: size.width / 2, y: size.height / 2)
                let n = Int(span / cell)
                var rng = SplitMix64(seed: hole.seed &+ UInt64(tick))
                for gy in -n...n {
                    for gx in -n...n {
                        let dx = CGFloat(gx) * cell, dy = CGFloat(gy) * cell
                        let d = (dx * dx + dy * dy).squareRoot()
                        let a = atan2(dy, dx)
                        let edge = hole.radius * grow * Self.edge(bumps, angle: a)
                        let rect = CGRect(x: mid.x + dx - cell / 2, y: mid.y + dy - cell / 2, width: cell, height: cell)
                        let flick = Double(rng.next() % 100) / 100
                        if d < edge - cell * 1.5 {
                            c.fill(Path(rect), with: .color(Color(hex: "0B0710")))
                        } else if d < edge - cell * 0.5 {
                            // The inner lip glows deep red.
                            c.fill(Path(rect), with: .color(Color(hex: "5A1010").opacity(0.9)))
                        } else if d < edge + cell * 0.6 {
                            // The burning edge: flickers yellow, orange and red.
                            let fire = flick < 0.3 ? "FFE25A" : flick < 0.75 ? "FF8A3D" : "E83A2A"
                            c.fill(Path(rect), with: .color(Color(hex: fire)))
                        } else if d < edge + cell * 1.6 {
                            c.fill(Path(rect), with: .color(Color(hex: flick < 0.15 ? "FF8A3D" : "2A1A12").opacity(0.85)))
                        } else if d < edge + cell * 3, flick < 0.55 {
                            // Scorched, sooty fringe.
                            c.fill(Path(rect), with: .color(Color(hex: "2A1A12").opacity(0.35)))
                        }
                    }
                }
                // Embers rising off the rim and fading.
                for i in 0..<6 {
                    let life = (e * 0.8 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
                    let a = Double(i) * 2.1 + Double(hole.seed % 7)
                    let r = hole.radius * Self.edge(bumps, angle: CGFloat(a.truncatingRemainder(dividingBy: 2 * .pi)) - .pi)
                    let x = mid.x + CGFloat(cos(a)) * r + CGFloat(sin(life * 9 + a)) * 3
                    let y = mid.y + CGFloat(sin(a)) * r - CGFloat(life) * 26
                    c.fill(Path(CGRect(x: x.rounded(), y: y.rounded(), width: 3, height: 3)),
                           with: .color(Color(hex: life < 0.5 ? "FFE25A" : "FF8A3D").opacity(1 - life)))
                }
            }
        }
        .frame(width: span * 2, height: span * 2)
        .position(hole.at)
        .allowsHitTesting(false)
    }

    /// The edge distance at an angle, smoothly between the 16 bumps.
    static func edge(_ bumps: [CGFloat], angle: CGFloat) -> CGFloat {
        let f = (angle + .pi) / (2 * .pi) * CGFloat(bumps.count)
        let i = Int(f.rounded(.down)) % bumps.count
        let k = f - f.rounded(.down)
        return bumps[i] * (1 - k) + bumps[(i + 1) % bumps.count] * k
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
