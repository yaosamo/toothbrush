import SwiftUI

/// A wave of alien ships in space, in the style of the old arcade shooters (our own ships): they swoop in one by
/// one into a formation, sway there, take turns diving down in loops, and fly off after a while. The laser beam
/// blows up any ship it touches. Positions are a function of time, so drawing and hit-testing agree.
@Observable
final class ShipWave {
    struct Ship {
        let kind: Int       // 0 bug, 1 stinger
        let slot: (col: Int, row: Int)
        var blownAt: TimeInterval?
    }

    let start = Date.timeIntervalSinceReferenceDate
    let size: CGSize
    private(set) var ships: [Ship]
    /// How long the wave stays before the survivors fly off, and how long that takes.
    static let stay: Double = 28, exit: Double = 2.5
    static let shipSize: CGFloat = 46
    /// The lowest a ship goes (fraction of the screen height): above the pet's head.
    static let lowest: CGFloat = 0.34

    init(size: CGSize) {
        self.size = size
        ships = (0..<8).map { i in Ship(kind: i < 4 ? 0 : 1, slot: (i % 4, i / 4)) }
    }

    var cleared: Bool { ships.allSatisfy { $0.blownAt != nil } }
    func finished(at now: TimeInterval) -> Bool {
        let t = now - start
        if let last = ships.compactMap(\.blownAt).max(), cleared { return now - last > 1 }
        return t > Self.stay + Self.exit
    }

    /// Where ship `i` is at time `now` (nil before it enters or after it's gone).
    func position(_ i: Int, at now: TimeInterval) -> CGPoint? {
        let w = size.width, h = size.height
        let t = now - start
        let ship = ships[i]
        let slot = CGPoint(x: w * (0.2 + 0.2 * CGFloat(ship.slot.col)), y: h * (0.17 + 0.075 * CGFloat(ship.slot.row)))
        let sway = CGPoint(x: CGFloat(sin(t * 0.8)) * w * 0.06, y: CGFloat(sin(t * 1.6 + Double(i))) * 3)
        let home = CGPoint(x: slot.x + sway.x, y: slot.y + sway.y)
        // Entry: one after another, looping in from alternating top corners.
        let enterAt = Double(i) * 0.35, enterFor = 2.2
        if t < enterAt { return nil }
        if t < enterAt + enterFor {
            let u = (t - enterAt) / enterFor
            let fromLeft = i % 2 == 0
            let a = CGPoint(x: fromLeft ? -40 : w + 40, y: h * 0.04)
            let c1 = CGPoint(x: fromLeft ? w * 0.85 : w * 0.15, y: h * 0.38)
            let c2 = CGPoint(x: w * 0.5, y: h * 0.4)
            return Self.bezier(a, c1, c2, home, u)
        }
        // Leaving: everyone climbs off the top.
        if t > Self.stay {
            let u = (t - Self.stay) / Self.exit
            return u > 1 ? nil : CGPoint(x: home.x, y: home.y - CGFloat(u * u) * h * 0.5)
        }
        // Dives: each ship in turn swoops in a loop across the sky and back to its place (staying up above the pet).
        let diveEvery = 3.2, diveFor = 3.0
        let since = t - (enterAt + enterFor + 2 + Double(i) * diveEvery)
        let cycle = diveEvery * Double(ships.count)
        if since > 0 {
            let k = since.truncatingRemainder(dividingBy: cycle)
            if k < diveFor {
                let u = k / diveFor
                let side: CGFloat = i % 2 == 0 ? 1 : -1
                let low = CGPoint(x: w * 0.5 + side * w * 0.3, y: Self.lowest * h)
                if u < 0.5 {
                    return Self.bezier(home, CGPoint(x: home.x - side * w * 0.3, y: home.y + h * 0.06),
                                       CGPoint(x: low.x + side * w * 0.15, y: low.y - h * 0.04), low, u * 2)
                }
                return Self.bezier(low, CGPoint(x: low.x - side * w * 0.3, y: low.y + h * 0.02),
                                   CGPoint(x: home.x + side * w * 0.3, y: home.y + h * 0.06), home, (u - 0.5) * 2)
            }
        }
        return home
    }

    /// The laser blows up any ship the beam passes through. Returns where ships blew up.
    func hit(beamFrom eyes: [CGPoint], to target: CGPoint, at now: TimeInterval) -> [CGPoint] {
        var booms: [CGPoint] = []
        for i in ships.indices where ships[i].blownAt == nil {
            guard let p = position(i, at: now) else { continue }
            let near = eyes.contains { Self.distance(from: p, toSegment: $0, target) < Self.shipSize * 0.45 }
                || hypot(p.x - target.x, p.y - target.y) < Self.shipSize * 0.6
            if near {
                ships[i].blownAt = now
                booms.append(p)
            }
        }
        return booms
    }

    private static func bezier(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint, _ u: Double) -> CGPoint {
        let u = CGFloat(u), v = 1 - u
        return CGPoint(x: v * v * v * a.x + 3 * v * v * u * b.x + 3 * v * u * u * c.x + u * u * u * d.x,
                       y: v * v * v * a.y + 3 * v * v * u * b.y + 3 * v * u * u * c.y + u * u * u * d.y)
    }

    private static func distance(from p: CGPoint, toSegment a: CGPoint, _ b: CGPoint) -> CGFloat {
        let ab = CGPoint(x: b.x - a.x, y: b.y - a.y)
        let len2 = ab.x * ab.x + ab.y * ab.y
        guard len2 > 0 else { return hypot(p.x - a.x, p.y - a.y) }
        let u = max(0, min(1, ((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / len2))
        return hypot(p.x - (a.x + ab.x * u), p.y - (a.y + ab.y * u))
    }
}

/// Draws a ship wave in one canvas (cheap: the ships' pixels are built into shapes once, see ShipArt.shapes):
/// flapping ships, and an explosion (flash, ring and flying debris) where one was hit.
struct ShipsView: View {
    let wave: ShipWave

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let now = ctx.date.timeIntervalSinceReferenceDate
            let flap = Int(now * 4) % 2
            Canvas { c, _ in
                let w = ShipWave.shipSize, px = w / 13, h = px * 10
                for (i, ship) in wave.ships.enumerated() {
                    if let boom = ship.blownAt {
                        if now - boom < 0.9, let p = wave.position(i, at: boom) {
                            Explosion.draw(in: &c, at: p, age: now - boom, seed: i)
                        }
                    } else if let p = wave.position(i, at: now) {
                        var s = c
                        s.translateBy(x: p.x - w / 2, y: p.y - h / 2)
                        s.scaleBy(x: px, y: px)
                        for (color, shape) in ShipArt.shapes[ship.kind][flap] { s.fill(shape, with: .color(color)) }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityIdentifier("ships")
        .accessibilityValue("\(wave.ships.filter { $0.blownAt == nil }.count)")
    }
}

/// A pixel explosion: white flash, an orange ring growing out, and chunks flying apart.
enum Explosion {
    static func draw(in c: inout GraphicsContext, at mid: CGPoint, age: Double, seed: Int) {
        let u = CGFloat(min(1, age / 0.9))
        if age < 0.12 {
            c.fill(Path(ellipseIn: CGRect(x: mid.x - 30, y: mid.y - 30, width: 60, height: 60)), with: .color(.white))
        }
        let r = 10 + u * 46
        c.stroke(Path(ellipseIn: CGRect(x: mid.x - r, y: mid.y - r, width: r * 2, height: r * 2)),
                 with: .color(Color(hex: "FF8A3D").opacity(Double(1 - u))), lineWidth: 6 * (1 - u) + 1)
        for k in 0..<14 {
            let a = Double(k) / 14 * .pi * 2 + Double(seed)
            let v = 40 + CGFloat((k * 37 + seed * 11) % 50)
            let d = v * u
            let s: CGFloat = k % 3 == 0 ? 7 : 5
            let color = ["FFF3B0", "FFE25A", "FF8A3D", "E84A5A"][k % 4]
            c.fill(Path(CGRect(x: mid.x + CGFloat(cos(a)) * d - s / 2, y: mid.y + CGFloat(sin(a)) * d - s / 2, width: s, height: s)),
                   with: .color(Color(hex: color).opacity(Double(1 - u))))
        }
    }
}

enum ShipArt {
    static let palette: [Character: Color] = [
        "K": Color(hex: "1F1A26"), "P": Color(hex: "9B5CF0"), "p": Color(hex: "C8A0FF"), "Y": Color(hex: "FFE25A"),
        "R": Color(hex: "E84A5A"), "B": Color(hex: "3C7FD8"), "b": Color(hex: "8CC8FF"), "W": .white, "O": Color(hex: "FF8A3D"),
    ]
    /// Each frame's pixels grouped into one shape per color (in sprite pixels), built once.
    static let shapes: [[[(Color, Path)]]] = frames.map { kind in
        kind.map { rows in
            var paths: [Character: Path] = [:]
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() where palette[ch] != nil {
                    paths[ch, default: Path()].addRect(CGRect(x: x, y: y, width: 1, height: 1).insetBy(dx: -0.02, dy: -0.02))
                }
            }
            return paths.map { (palette[$0.key]!, $0.value) }
        }
    }

    static let frames: [[[String]]] = [[
        ["...K.....K...", "....K...K....", "...KKKKKKK...", "..KPPpPpPPK..", "KKKPWKPKWPKKK",
         "KYKPPPPPPPKYK", "KYYKPPPPPKYYK", "KYKKKRRRKKKYK", "KK..KKRKK..KK", ".....KKK....."],
        ["...K.....K...", "....K...K....", "...KKKKKKK...", "..KPPpPpPPK..", ".KKPWKPKWPKK.",
         "KYYKPPPPPKYYK", "KYYYKPPPKYYYK", ".KKKKRRRKKKK.", "....KKRKK....", ".....KKK....."],
    ], [
        ["......K......", ".....KbK.....", "....KBbBK....", "KK..KBWBK..KK", "KRK.KBBBK.KRK",
         "KRRKKBBBKKRRK", "KRRRKBBBKRRRK", ".KRRKKOKKRRK.", "..KK.KOK.KK..", "......K......"],
        ["......K......", ".....KbK.....", "....KBbBK....", "....KBWBK....", "KK.KKBBBKK.KK",
         "KRKRKBBBKRKRK", "KRRRKBBBKRRRK", "KRRRKKOKKRRRK", ".KK..KOK..KK.", "......K......"],
    ]]
}
