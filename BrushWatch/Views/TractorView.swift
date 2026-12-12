import SwiftUI
import UIKit

/// Our own blue tractor (pixel art, facing right). Two frames so the wheel spokes turn.
struct TractorView: View {
    var frame = 0

    var body: some View {
        PixelSprite(rows: frame == 0 ? Self.frame0 : Self.frame1, palette: Self.palette)
    }

    /// Sprite size in pixels (width × height).
    static let gridSize = CGSize(width: 34, height: 22)
    /// The top of the exhaust pipe, in sprite pixels (smoke comes out here).
    static let exhaust = CGPoint(x: 21.5, y: 0)

    static let palette: [Character: Color] = [
        "K": .ink, "B": Color(hex: "4A90E2"), "L": Color(hex: "8CC4FF"), "W": Color(hex: "CFEAFF"),
        "Y": Color(hex: "C8902E"), "D": Color(hex: "284678"), "H": Color(hex: "FFE25A"), "N": Color(hex: "3466AA"),
        "T": Color(hex: "2A2A2E"), "G": Color(hex: "9AA0A8"), "S": Color(hex: "5A6068"),
    ]

    static let frame0 = [
        "...................KYYK...........",
        "....KKKKKKKKKKKK...KYYYK..........",
        "...KLLLLLLLLLLLLK...KYYK..........",
        "...KBBBBBBBBBBBBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBKKKKKYYKKKKKKKK...",
        "...KBBWWWWBWWWWBLLLLLLLLLLLLLLLK..",
        "...KBBBBTTTBBBBBBBBBBBBBBBBBBHHK..",
        "...KBBTTTTTTTBBBNNNNNBBBBBBBDDDK..",
        "...KBTTTTTTTTTBBNNNNNBBBBBBBBBBK..",
        "...KTTTTTTTTTTTBBBBBBBBBBBBBDDDK..",
        "...KTTTGGGGGTTTNBBBBBBBBBTTTBBBK..",
        "..KTTTTGGSGGTTTTBBBBBBBTTTTTTTBK..",
        "..KTTTTGSSSGTTTTKKKKKKKTTTTTTTK...",
        "..KTTTTGGSGGTTTTK....KTTTGSGTTTK..",
        "...KTTTGGGGGTTTK.....KTTTSSSTTTK..",
        "...KTTTTTTTTTTTK.....KTTTGSGTTTK..",
        "....KTTTTTTTTTK.......KTTTTTTTK...",
        ".....KTTTTTTTK........KTTTTTTTK...",
        "......KKTTTKK..........KKTTTKK....",
    ]
    static let frame1 = [
        "...................KYYK...........",
        "....KKKKKKKKKKKK...KYYYK..........",
        "...KLLLLLLLLLLLLK...KYYK..........",
        "...KBBBBBBBBBBBBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBK...KYYK..........",
        "...KBBWWWWBWWWWBKKKKKYYKKKKKKKK...",
        "...KBBWWWWBWWWWBLLLLLLLLLLLLLLLK..",
        "...KBBBBTTTBBBBBBBBBBBBBBBBBBHHK..",
        "...KBBTTTTTTTBBBNNNNNBBBBBBBDDDK..",
        "...KBTTTTTTTTTBBNNNNNBBBBBBBBBBK..",
        "...KTTTTTTTTTTTBBBBBBBBBBBBBDDDK..",
        "...KTTTGGGGGTTTNBBBBBBBBBTTTBBBK..",
        "..KTTTTGSGSGTTTTBBBBBBBTTTTTTTBK..",
        "..KTTTTGGSGGTTTTKKKKKKKTTTTTTTK...",
        "..KTTTTGSGSGTTTTK....KTTTSGSTTTK..",
        "...KTTTGGGGGTTTK.....KTTTGSGTTTK..",
        "...KTTTTTTTTTTTK.....KTTTSGSTTTK..",
        "....KTTTTTTTTTK.......KTTTTTTTK...",
        ".....KTTTTTTTK........KTTTTTTTK...",
        "......KKTTTKK..........KKTTTKK....",
    ]
}

/// One trip across the back of the room: drives from one side to the other, puffing smoke, then calls `onDone`.
struct TractorDrive: View {
    let leftToRight: Bool
    /// Screen width, and the y of the line its wheels roll on.
    let width: CGFloat
    let groundY: CGFloat
    var size: CGFloat = 96
    var duration: Double = 9
    /// Tapped into a wheelie: where it is (e.g. to drop a gem there).
    var onWheelie: (CGPoint) -> Void = { _ in }
    /// This one breaks down and blows up, this many seconds in (nil: it makes it across).
    var boomAt: Double?
    /// It just blew up here.
    var onBoom: (CGPoint) -> Void = { _ in }
    let onDone: () -> Void
    @State private var start = Date.now
    /// Tapped: pops a wheelie (front up, on its back wheels) for a moment.
    @State private var wheelieAt: Date?
    @State private var exploded = false

    /// Where the big back wheel touches the ground, as a fraction of the sprite (it tips up around this).
    static let rearWheel = UnitPoint(x: 9.5 / 34, y: 1)

    var body: some View {
        let h = size * TractorView.gridSize.height / TractorView.gridSize.width
        let from = leftToRight ? -size : width + size, to = leftToRight ? width + size : -size
        // Moved frame by frame (not with withAnimation) so a tap hits the tractor where it's drawn.
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let age = ctx.date.timeIntervalSince(start)
            let x = from + (to - from) * progress(at: age)
            if let boomAt, age >= boomAt {
                TractorWreck(age: age - boomAt, size: size, direction: leftToRight ? 1 : -1)
                    .position(x: x, y: groundY - h / 2)
            } else {
            // About to blow: it slows down, shakes harder and harder, flashes, and coughs black smoke.
            let trouble = boomAt.map { max(0, 1 - ($0 - age) / Self.sputterFor) } ?? 0
            let frame = Int(t * 8) % 2
            let lift = wheelieAt.map { Self.wheelie(ctx.date.timeIntervalSince($0)) } ?? 0
            ZStack {
                TractorView(frame: frame)
                    .frame(width: size, height: h)
                    .colorMultiply(trouble > 0 && Int(t * (6 + 8 * trouble)) % 2 == 0 ? Color(hex: "FF9080") : .white)
                    .scaleEffect(1 + 0.12 * trouble, anchor: .bottom)
                    .offset(x: trouble > 0 ? sin(t * 70) * 4 * trouble : 0)
                    .offset(y: frame == 0 || lift > 0 ? 0 : -1)  // engine rumble
                smoke(t: t, h: h, puffing: lift > 0 || trouble > 0, black: trouble > 0)
            }
            .rotationEffect(.degrees(-lift), anchor: Self.rearWheel)
            // Faces the way it drives.
            .scaleEffect(x: leftToRight ? 1 : -1)
            .frame(width: size, height: h)
            .contentShape(Rectangle())
            .onTapGesture { popWheelie() }
            .position(x: x, y: groundY - h / 2)
            }
        }
        .task {
            guard let boomAt else { return }
            try? await Task.sleep(for: .seconds(boomAt))
            guard !Task.isCancelled else { return }
            exploded = true
            Sounds.shared.play(.boom)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            onBoom(CGPoint(x: from + (to - from) * progress(at: boomAt), y: groundY - h / 2))
        }
        .accessibilityElement()
        .accessibilityValue(exploded ? "boom" : "")
        .accessibilityIdentifier("tractor")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { popWheelie() }
        .onAppear {
            start = .now
            DispatchQueue.main.asyncAfter(deadline: .now() + (boomAt.map { $0 + TractorWreck.length } ?? duration) + 0.1, execute: onDone)
        }
    }

    static let sputterFor = 1.6

    /// How far across it is, 0...1. One that's breaking down rolls to a stop.
    private func progress(at age: Double) -> CGFloat {
        guard let boomAt else { return CGFloat(min(1, age / duration)) }
        let sputter = min(max(age - (boomAt - Self.sputterFor), 0), Self.sputterFor)
        // Full speed until the trouble starts, then evenly down to a standstill.
        let driven = min(age, boomAt - Self.sputterFor) + sputter - sputter * sputter / (2 * Self.sputterFor)
        return CGFloat(min(1, driven / duration))
    }

    private func popWheelie() {
        guard !exploded else { return }
        if let w = wheelieAt, Date.now.timeIntervalSince(w) < Self.wheelieLength { return }
        wheelieAt = .now
        let from = leftToRight ? -size : width + size, to = leftToRight ? width + size : -size
        let p = progress(at: Date.now.timeIntervalSince(start))
        onWheelie(CGPoint(x: from + (to - from) * p, y: groundY))
        Sounds.shared.play(.boing)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static let wheelieLength = 1.9

    /// Degrees the front is tipped up, `e` seconds into a wheelie: rears up, wobbles balancing, thumps down with a bounce.
    static func wheelie(_ e: Double) -> Double {
        let up = 0.22, hold = 1.25, down = 0.2
        switch e {
        case ..<0: return 0
        case ..<up: return 26 * (1 - pow(1 - e / up, 2))
        case ..<(up + hold): return 26 + sin((e - up) * 9) * 4
        case ..<(up + hold + down): return 26 * (1 - pow((e - up - hold) / down, 2))
        case ..<wheelieLength: return abs(sin((e - up - hold - down) / (wheelieLength - up - hold - down) * .pi)) * 5
        default: return 0
        }
    }

    /// Three puffs rising from the exhaust and drifting back as they fade.
    private func smoke(t: Double, h: CGFloat, puffing: Bool = false, black: Bool = false) -> some View {
        let px = size / TractorView.gridSize.width
        let origin = CGPoint(x: TractorView.exhaust.x * px - size / 2, y: TractorView.exhaust.y * px - h / 2)
        return ZStack {
            ForEach(0..<3, id: \.self) { i in
                // Revving during a wheelie: puffs come faster.
                let p = (t * (puffing ? 2.2 : 0.9) + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let s = (5 + CGFloat(p) * 7) * (black ? 1.5 : 1)
                Rectangle().fill(Color(hex: black ? "3A3A44" : "D8D8E0"))
                    .overlay(Rectangle().stroke(Color.ink.opacity(0.6), lineWidth: 1))
                    .frame(width: s, height: s)
                    .offset(x: origin.x - CGFloat(p) * 16, y: origin.y - 4 - CGFloat(p) * 26)
                    .opacity(1 - p)
            }
        }
    }
}

/// What's left of a tractor that blew up: a big cartoon explosion, smoke, bits of blue, and the two wheels
/// bouncing away. `age` is seconds since the bang.
struct TractorWreck: View {
    let age: Double
    let size: CGFloat
    /// Which way it was driving (1 right, -1 left): the front wheel bounces on that way.
    let direction: CGFloat

    static let length = 2.4

    private static let wheel = [
        "...KKKKK...",
        ".KKTTTTTKK.",
        ".KTTTTTTTK.",
        "KTTTGGGTTTK",
        "KTTGGSGGTTK",
        "KTTGSSSGTTK",
        "KTTGGSGGTTK",
        "KTTTGGGTTTK",
        ".KTTTTTTTK.",
        ".KKTTTTTKK.",
        "...KKKKK...",
    ]

    var body: some View {
        let h = size * TractorView.gridSize.height / TractorView.gridSize.width
        let gone = min(1, max(0, (age - Self.length + 0.5) / 0.5))
        ZStack {
            // Smoke billowing up from where it stood.
            ForEach(0..<7, id: \.self) { i in
                let delay = Double(i) * 0.09, p = min(1, max(0, (age - delay) / 1.7))
                let s = 16 + CGFloat(i * 7 % 5) * 5 + CGFloat(p) * 20
                Rectangle().fill(Color(hex: i % 2 == 0 ? "4A4A56" : "7A7A88"))
                    .overlay(Rectangle().stroke(Color.ink.opacity(0.5), lineWidth: 1.5))
                    .frame(width: s, height: s)
                    .offset(x: CGFloat(i - 3) * 13 * (0.6 + CGFloat(p)), y: h * 0.2 - CGFloat(p) * (50 + CGFloat(i * 13 % 40)))
                    .opacity(age < delay ? 0 : 1 - p)
            }
            Canvas { c, s in
                let mid = CGPoint(x: s.width / 2, y: s.height / 2)
                // A big bang with two smaller ones right after.
                for (delay, dx, dy, scale) in [(0.0, 0.0, 0.0, 1.9), (0.16, -30.0, 10.0, 1.1), (0.3, 28.0, -14.0, 1.2)] where age > delay && age - delay < 0.9 {
                    var b = c
                    b.translateBy(x: mid.x + dx, y: mid.y + dy)
                    b.scaleBy(x: scale, y: scale)
                    Explosion.draw(in: &b, at: .zero, age: age - delay, seed: Int(dx))
                }
                // Bits of blue tractor raining down.
                for k in 0..<12 {
                    let vx = CGFloat(k - 6) * 22 + 11, vy = -CGFloat(150 + k * 53 % 130)
                    let y = min(vy * age + 320 * age * age, h * 0.46)
                    let px: CGFloat = k % 3 == 0 ? 10 : 7
                    let r = CGRect(x: mid.x + vx * min(age, 1.3) - px / 2, y: mid.y + y - px / 2, width: px, height: px)
                    c.fill(Path(r.insetBy(dx: -1.5, dy: -1.5)), with: .color(.ink.opacity(1 - gone)))
                    c.fill(Path(r), with: .color(Color(hex: ["4A90E2", "8CC4FF", "284678", "FFE25A"][k % 4]).opacity(1 - gone)))
                }
            }
            .frame(width: 360, height: 360)
            wheel(h: h, size: size * 0.4, from: -size * 0.22, speed: -70).opacity(1 - gone)
            wheel(h: h, size: size * 0.29, from: size * 0.26, speed: 95).opacity(1 - gone)
        }
        .scaleEffect(x: direction)
        .frame(width: size, height: h)
        .allowsHitTesting(false)
    }

    /// Thrown up, then bouncing along the ground, lower each time.
    private func wheel(h: CGFloat, size d: CGFloat, from x: CGFloat, speed: CGFloat) -> some View {
        PixelSprite(rows: Self.wheel, palette: TractorView.palette)
            .frame(width: d, height: d)
            .rotationEffect(.degrees(age * Double(speed) * 5))
            .offset(x: x + speed * age, y: h / 2 - d / 2 - Self.bounce(age))
    }

    /// Height off the ground of something bouncing.
    static func bounce(_ age: Double) -> CGFloat {
        var t = age
        for (hang, height) in [(0.9, 85.0), (0.55, 34.0), (0.35, 12.0)] {
            if t < hang { let u = t / hang; return height * 4 * u * (1 - u) }
            t -= hang
        }
        return 0
    }
}
