import SwiftUI

/// A wooden kung fu training dummy: a post with three wooden arms and a leg, on a stand. Rises from the floor
/// for kung fu tricks; when struck it wobbles back and forth on its base.
struct TrainingDummy: View {
    /// When it was last struck (it wobbles, settling over about a second).
    var hitAt: Date?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: hitAt.map { Date.now.timeIntervalSince($0) > 1.5 } ?? true)) { ctx in
            let e = hitAt.map { ctx.date.timeIntervalSince($0) } ?? 99
            let wobble = e < 1.5 ? sin(e * 22) * 11 * exp(-e * 3.5) : 0
            PixelSprite(rows: Self.rows, palette: Self.palette)
                .rotationEffect(.degrees(wobble), anchor: .bottom)
                .offset(x: e < 0.08 ? 4 : 0)  // knocked back a touch at the moment of impact
        }
        .aspectRatio(16 / 29, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityIdentifier("dummy")
    }

    static let palette: [Character: Color] = [
        "K": Color(hex: "241C29"), "W": Color(hex: "B87A46"), "w": Color(hex: "D69860"),
        "D": Color(hex: "84522C"), "d": Color(hex: "643C1E"),
    ]

    static let rows = [
        ".....KKKKKK.....",
        "....KwwWWWDK....",
        "....KwWWWWDK....",
        "....KwWWWWDK....",
        "KKKKKwWWWWDK....",
        "KwWWWWWWWWDK....",
        "KDDDDKWWWWDK....",
        "KKKKKwWWWWDKKKKK",
        "....KwWWWWWWWWwK",
        "....KwWWWWDKDDDK",
        "KKKKKwWWWWDKKKKK",
        "KwWWWWWWWWDK....",
        "KDDDDKWWWWDK....",
        "KKKKKwWWWWDK....",
        "....KwWWWWDK....",
        "....KwWWWWDK....",
        "....KwWWWWDK....",
        "....KwWWWWDKKKK.",
        "....KwWWWWWWWWDK",
        "....KwWWWWDKKDDK",
        "....KwWWWWDK.KDK",
        "....KwWWWWDK.KDK",
        "....KwWWWWDK.KKK",
        "....KwWWWWDK....",
        "....KwWWWWDK....",
        "..KKKKKKKKKKKK..",
        "..KddDDDDDDddK..",
        ".KddddddddddddK.",
        ".KKKKKKKKKKKKKK.",
    ]
}
