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
    let onDone: () -> Void
    @State private var start = Date.now
    /// Tapped: pops a wheelie (front up, on its back wheels) for a moment.
    @State private var wheelieAt: Date?

    /// Where the big back wheel touches the ground, as a fraction of the sprite (it tips up around this).
    static let rearWheel = UnitPoint(x: 9.5 / 34, y: 1)

    var body: some View {
        let h = size * TractorView.gridSize.height / TractorView.gridSize.width
        let from = leftToRight ? -size : width + size, to = leftToRight ? width + size : -size
        // Moved frame by frame (not with withAnimation) so a tap hits the tractor where it's drawn.
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let p = min(1, ctx.date.timeIntervalSince(start) / duration)
            let frame = Int(t * 8) % 2
            let lift = wheelieAt.map { Self.wheelie(ctx.date.timeIntervalSince($0)) } ?? 0
            ZStack {
                TractorView(frame: frame)
                    .frame(width: size, height: h)
                    .offset(y: frame == 0 || lift > 0 ? 0 : -1)  // engine rumble
                smoke(t: t, h: h, puffing: lift > 0)
            }
            .rotationEffect(.degrees(-lift), anchor: Self.rearWheel)
            // Faces the way it drives.
            .scaleEffect(x: leftToRight ? 1 : -1)
            .frame(width: size, height: h)
            .contentShape(Rectangle())
            .onTapGesture { popWheelie() }
            .position(x: from + (to - from) * p, y: groundY - h / 2)
        }
        .accessibilityElement()
        .accessibilityIdentifier("tractor")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { popWheelie() }
        .onAppear {
            start = .now
            DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.1, execute: onDone)
        }
    }

    private func popWheelie() {
        if let w = wheelieAt, Date.now.timeIntervalSince(w) < Self.wheelieLength { return }
        wheelieAt = .now
        let from = leftToRight ? -size : width + size, to = leftToRight ? width + size : -size
        let p = min(1, Date.now.timeIntervalSince(start) / duration)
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
    private func smoke(t: Double, h: CGFloat, puffing: Bool = false) -> some View {
        let px = size / TractorView.gridSize.width
        let origin = CGPoint(x: TractorView.exhaust.x * px - size / 2, y: TractorView.exhaust.y * px - h / 2)
        return ZStack {
            ForEach(0..<3, id: \.self) { i in
                // Revving during a wheelie: puffs come faster.
                let p = (t * (puffing ? 2.2 : 0.9) + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let s = 5 + CGFloat(p) * 7
                Rectangle().fill(Color(hex: "D8D8E0"))
                    .overlay(Rectangle().stroke(Color.ink.opacity(0.6), lineWidth: 1))
                    .frame(width: s, height: s)
                    .offset(x: origin.x - CGFloat(p) * 16, y: origin.y - 4 - CGFloat(p) * 26)
                    .opacity(1 - p)
            }
        }
    }
}
