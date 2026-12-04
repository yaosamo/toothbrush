import SwiftUI

/// One spot along a laser cut. `heated` is when the beam was last on it (it cools from white-hot after that);
/// `dwell` is how long the beam sat there (the longer, the deeper and wider it burns through).
struct BurnPoint {
    var at: CGPoint
    var heated: TimeInterval
    var dwell: Double = 0
}

/// One continuous cut: from touching down to lifting the finger.
struct BurnStroke: Identifiable {
    let id = UUID()
    var points: [BurnPoint]
}

/// Laser burns in the wall: a black cut through it with a charred edge and soot around, glowing white-hot where
/// the beam is and cooling through yellow, orange and red behind it, with embers still smouldering in old cuts.
/// Sparks fly and smoke rises where the beam touches.
struct LaserBurnsView: View {
    let strokes: [BurnStroke]
    /// Where the beam is touching right now, if it's firing.
    let touch: CGPoint?

    /// Cooling: how hot a spot `age` seconds after the beam left it looks.
    private static func heat(_ age: Double) -> (Color, Double)? {
        switch age {
        case ..<0.12: (Color(hex: "FFFBE8"), 1)
        case ..<0.6: (Color(hex: "FFE25A"), 1)
        case ..<1.6: (Color(hex: "FF8A3D"), 1 - (age - 0.6) * 0.25)
        case ..<4: (Color(hex: "E83A2A"), 0.75 - (age - 1.6) * 0.25)
        default: nil
        }
    }

    /// Radius of the burnt-through hole at a spot: thin for a quick swipe, bigger the longer the beam stayed.
    private static func core(_ p: BurnPoint) -> CGFloat { 3 + CGFloat(min(p.dwell, 1.6)) * 15 }

    var body: some View {
        ZStack {
            // The burnt marks themselves don't change once cool: drawn without the animation clock, so lots of
            // burns stay cheap (only redrawn when a cut changes).
            Canvas { c, _ in
                for s in strokes { drawScar(s, in: &c) }
            }
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                let now = ctx.date.timeIntervalSinceReferenceDate
                Canvas { c, _ in
                    for s in strokes { drawHeat(s, in: &c, now: now) }
                }
            }
            Canvas { c, _ in
                for s in strokes { drawHole(s, in: &c) }
            }
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                let now = ctx.date.timeIntervalSinceReferenceDate
                Canvas { c, _ in
                    for s in strokes { drawEmbers(s, in: &c, now: now) }
                    for s in strokes { drawSmoke(s, in: &c, now: now) }
                    if let touch { drawContact(at: touch, in: &c, now: now) }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func line(_ s: BurnStroke) -> Path {
        var p = Path()
        guard let first = s.points.first else { return p }
        p.move(to: first.at)
        for pt in s.points.dropFirst() { p.addLine(to: pt.at) }
        if s.points.count == 1 { p.addLine(to: CGPoint(x: first.at.x + 0.1, y: first.at.y)) }
        return p
    }

    private func dots(_ s: BurnStroke, grow: CGFloat) -> Path {
        var p = Path()
        for pt in s.points where pt.dwell > 0.05 {
            let r = Self.core(pt) + grow
            p.addEllipse(in: CGRect(x: pt.at.x - r, y: pt.at.y - r, width: r * 2, height: r * 2))
        }
        return p
    }

    /// A ragged blob around each spot (a different wobble per spot), so the burnt edge isn't a clean line.
    private func ragged(_ s: BurnStroke, extra: CGFloat, jitter: CGFloat) -> Path {
        var p = Path()
        for (i, pt) in s.points.enumerated() {
            var h = UInt64(truncatingIfNeeded: i &* 2654435761) ^ UInt64(truncatingIfNeeded: s.id.hashValue)
            h = (h ^ (h >> 13)) &* 0x5bd1e995
            let r = (pt.dwell > 0.05 ? Self.core(pt) : 3) + extra + CGFloat(h % 100) / 100 * jitter
            let dx = CGFloat((h >> 8) % 100) / 100 * jitter - jitter / 2
            let dy = CGFloat((h >> 16) % 100) / 100 * jitter - jitter / 2
            p.addEllipse(in: CGRect(x: pt.at.x + dx - r, y: pt.at.y + dy - r, width: r * 2, height: r * 2))
        }
        return p
    }

    /// Soot blown around the cut, then the charred, blackened, ragged edge.
    private func drawScar(_ s: BurnStroke, in c: inout GraphicsContext) {
        c.drawLayer { l in
            l.addFilter(.blur(radius: 9))
            l.fill(ragged(s, extra: 14, jitter: 10), with: .color(Color(hex: "1A1008").opacity(0.4)))
        }
        c.fill(ragged(s, extra: 6, jitter: 5), with: .color(Color(hex: "3A2416").opacity(0.75)))
        c.fill(ragged(s, extra: 3.5, jitter: 3), with: .color(Color(hex: "1E120A").opacity(0.95)))
    }

    /// The glowing rim: hottest where the beam just was, with a soft bloom around it.
    private func drawHeat(_ s: BurnStroke, in c: inout GraphicsContext, now: TimeInterval) {
        guard s.points.contains(where: { now - $0.heated < 4 }) else { return }
        c.drawLayer { l in
            l.addFilter(.blur(radius: 5))
            segments(s, now: now) { path, color, a, r in
                l.stroke(path, with: .color(color.opacity(a * 0.8)), style: StrokeStyle(lineWidth: 22 + r * 2, lineCap: .round))
            }
        }
        segments(s, now: now) { path, color, a, r in
            c.stroke(path, with: .color(color.opacity(a)), style: StrokeStyle(lineWidth: 10 + r * 2, lineCap: .round))
        }
    }

    private func segments(_ s: BurnStroke, now: TimeInterval, _ draw: (Path, Color, Double, CGFloat) -> Void) {
        for (i, pt) in s.points.enumerated() {
            guard let (color, a) = Self.heat(now - pt.heated) else { continue }
            var p = Path()
            let prev = i > 0 ? s.points[i - 1].at : pt.at
            p.move(to: prev)
            p.addLine(to: i == 0 ? CGPoint(x: pt.at.x + 0.1, y: pt.at.y) : pt.at)
            draw(p, color, a, pt.dwell > 0.05 ? Self.core(pt) : 0)
        }
    }

    /// The cut itself: burnt right through to the dark behind the wall, with embers smouldering along the edge.
    private func drawHole(_ s: BurnStroke, in c: inout GraphicsContext) {
        let path = line(s)
        c.stroke(path, with: .color(Color(hex: "08050C")), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
        c.fill(dots(s, grow: 0), with: .color(Color(hex: "08050C")))
    }

    /// Embers: a few spots along old cuts glow now and then, so they keep smouldering.
    private func drawEmbers(_ s: BurnStroke, in c: inout GraphicsContext, now: TimeInterval) {
        let slice = Int(now * 6)
        for (i, pt) in s.points.enumerated() where now - pt.heated > 2 {
            var h = UInt64(truncatingIfNeeded: i &* 2654435761 &+ slice &* 40503) ^ UInt64(truncatingIfNeeded: s.id.hashValue)
            h = (h ^ (h >> 13)) &* 0x5bd1e995
            guard h % 23 == 0 else { continue }
            let r = Self.core(pt) * (pt.dwell > 0.05 ? 1 : 0.6) + 2
            let a = Double((h >> 8) % 100) / 100 * .pi * 2
            let e = CGPoint(x: pt.at.x + cos(a) * r, y: pt.at.y + sin(a) * r)
            c.fill(Path(ellipseIn: CGRect(x: e.x - 1.5, y: e.y - 1.5, width: 3, height: 3)),
                   with: .color(Color(hex: h % 2 == 0 ? "FF8A3D" : "E83A2A").opacity(0.8)))
        }
    }

    /// Smoke curling up from freshly burnt spots.
    private func drawSmoke(_ s: BurnStroke, in c: inout GraphicsContext, now: TimeInterval) {
        c.drawLayer { l in
            l.addFilter(.blur(radius: 4))
            for (i, pt) in s.points.enumerated() where i % 3 == 0 {
                let age = now - pt.heated
                guard age < 2.2 else { continue }
                let r = 5 + age * 9
                let x = pt.at.x + sin(age * 3 + Double(i)) * 6
                let y = pt.at.y - age * 34
                l.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                       with: .color(Color(hex: "6A6470").opacity(0.3 * (1 - age / 2.2))))
            }
        }
    }

    /// Where the beam hits: a white-hot flare and a spray of sparks falling away.
    private func drawContact(at p: CGPoint, in c: inout GraphicsContext, now: TimeInterval) {
        c.drawLayer { l in
            l.addFilter(.blur(radius: 8))
            l.fill(Path(ellipseIn: CGRect(x: p.x - 18, y: p.y - 18, width: 36, height: 36)), with: .color(Color(hex: "FFD27A").opacity(0.9)))
        }
        c.fill(Path(ellipseIn: CGRect(x: p.x - 6, y: p.y - 6, width: 12, height: 12)), with: .color(.white))
        for i in 0..<16 {
            let life = (now * 2.6 + Double(i) / 16).truncatingRemainder(dividingBy: 1)
            let born = Int(now * 2.6 + Double(i) / 16)
            var h = UInt64(truncatingIfNeeded: born &* 7919 &+ i &* 104729)
            h = (h ^ (h >> 15)) &* 0x2c1b3c6d
            let a = -Double.pi / 2 + (Double(h % 1000) / 1000 - 0.5) * 2.6
            let v = 70 + Double((h >> 10) % 90)
            let x = p.x + cos(a) * v * life
            let y = p.y + sin(a) * v * life + 160 * life * life
            let tx = p.x + cos(a) * v * max(0, life - 0.06)
            let ty = p.y + sin(a) * v * max(0, life - 0.06) + 160 * pow(max(0, life - 0.06), 2)
            var spark = Path()
            spark.move(to: CGPoint(x: tx, y: ty))
            spark.addLine(to: CGPoint(x: x, y: y))
            c.stroke(spark, with: .color(Color(hex: life < 0.4 ? "FFF3B0" : "FF8A3D").opacity(1 - life)), lineWidth: 2)
        }
    }
}

/// The laser beam from the pet's eyes to where it's burning: two red rays with a hot white core, flickering.
struct LaserBeam: View {
    let from: [CGPoint]
    let to: CGPoint

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let wobble = CGFloat(sin(t * 60)) * 1.5
            Canvas { c, _ in
                c.drawLayer { l in
                    l.addFilter(.blur(radius: 6))
                    for eye in from {
                        var p = Path(); p.move(to: eye); p.addLine(to: to)
                        l.stroke(p, with: .color(Color(hex: "FF2A2A").opacity(0.7)), lineWidth: 14 + wobble)
                    }
                }
                for eye in from {
                    var p = Path(); p.move(to: eye); p.addLine(to: to)
                    c.stroke(p, with: .color(Color(hex: "FF4A3A")), lineWidth: 5)
                    c.stroke(p, with: .color(.white), lineWidth: 2)
                    // Glowing eyes.
                    c.fill(Path(ellipseIn: CGRect(x: eye.x - 5, y: eye.y - 5, width: 10, height: 10)), with: .color(Color(hex: "FFD0C8")))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Laser Eyes' cutting layer, behind the pet: press anywhere to fire, drag to cut a burning line through the wall,
/// hold still to burn deeper. Keeps its own cuts (gone when it's removed, i.e. LASER OFF) and reports where the
/// beam is touching so the home screen can draw the beam from the pet's eyes. Burns are never trimmed: every one stays.
struct LaserCutter: View {
    /// Taking touches (not while a drawer or gift is open).
    let active: Bool
    @Binding var touch: CGPoint?
    let space: String

    @State private var strokes: [BurnStroke] = []
    @State private var dwell: Task<Void, Never>?
    private static let step: CGFloat = 4

    var body: some View {
        ZStack {
            LaserBurnsView(strokes: strokes, touch: touch)
            Color.clear.contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named(space))
                        .onChanged { burn(at: $0.location) }
                        .onEnded { _ in lift() }
                )
                .allowsHitTesting(active)
                .accessibilityIdentifier("laser.target")
                .accessibilityValue("\(strokes.count)")
        }
        .onDisappear { lift() }
    }

    private func burn(at p: CGPoint) {
        let now = Date.timeIntervalSinceReferenceDate
        if touch == nil || strokes.isEmpty {
            // Even a quick tap burns a proper hole.
            strokes.append(BurnStroke(points: [BurnPoint(at: p, heated: now, dwell: 0.35)]))
            Sounds.shared.play(.laser)
            Sounds.shared.startLoop(.laserHum, volume: 0.45)
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            startDwelling()
        } else if let last = strokes[strokes.count - 1].points.last?.at {
            // Fill in fast drags so the cut stays continuous.
            let d = hypot(p.x - last.x, p.y - last.y)
            if d >= Self.step {
                let n = Int(d / Self.step)
                for k in 1...n {
                    let f = CGFloat(k) / CGFloat(n)
                    strokes[strokes.count - 1].points.append(
                        BurnPoint(at: CGPoint(x: last.x + (p.x - last.x) * f, y: last.y + (p.y - last.y) * f), heated: now))
                }
            }
        }
        touch = p
    }

    /// While the finger is down, the spot under the beam keeps burning: hotter, deeper, wider.
    private func startDwelling() {
        dwell?.cancel()
        dwell = Task { @MainActor in
            var tick = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled, !strokes.isEmpty else { return }
                let s = strokes.count - 1
                guard let i = strokes[s].points.indices.last else { continue }
                strokes[s].points[i].dwell += 0.05
                strokes[s].points[i].heated = Date.timeIntervalSinceReferenceDate
                tick += 1
                if tick % 4 == 0 { UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.5) }
            }
        }
    }

    private func lift() {
        dwell?.cancel()
        dwell = nil
        if touch != nil { Sounds.shared.stopLoop(.laserHum) }
        touch = nil
    }
}
