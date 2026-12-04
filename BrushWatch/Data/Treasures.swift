import SwiftUI

/// Buried treasure for the Treasure Detector trick: coins and gems, kept on the museum shelf next to the moon
/// rocks (same 12×12 pixel grids). A new one is buried after every brushing until all have been found.
extension MoonRock {
    var isTreasure: Bool { Self.treasures.contains { $0.id == id } }

    private static let coin = [
        "....KKKK....",
        "..KKccccKK..",
        ".KccbbbbbaK.",
        ".KcbbccbbaK.",
        "KcbbcbbcbbaK",
        "KcbcbbbbcbaK",
        "KcbbcbbcbbaK",
        "KcbbbccbbbaK",
        ".KcbbbbbbaK.",
        ".KbaaaaaaaK.",
        "..KKaaaaKK..",
        "....KKKK....",
    ]
    private static let brilliant = [
        "............",
        "..KKKKKKKK..",
        ".KcbcbbcbbK.",
        "KcccbbbbbbaK",
        "KKKKKKKKKKKK",
        "KbbbbabbbbaK",
        ".KbbbabbbaK.",
        "..KbbabbaK..",
        "...KbabaK...",
        "....KbaK....",
        ".....KK.....",
        "............",
    ]
    private static let stepCut = [
        "............",
        ".KKKKKKKKKK.",
        "KcccccccccbK",
        "KcKKKKKKKKbK",
        "KcKbbbbbbKaK",
        "KcKbccbbbKaK",
        "KcKbbbbbbKaK",
        "KcKbbbbbaKaK",
        "KcKKKKKKKKaK",
        "KbaaaaaaaaaK",
        ".KKKKKKKKKK.",
        "............",
    ]
    private static let round = [
        "............",
        "....KKKK....",
        "..KKccbbKK..",
        ".KcWWcbbbbK.",
        ".KcWcbbbbaK.",
        ".KccbbbbbaK.",
        ".KbbbbbbbaK.",
        ".KbbbbbbaaK.",
        "..KbbbaaaK..",
        "...KKKKKK...",
        "............",
        "............",
    ]

    private static func shades(_ light: String, _ mid: String, _ dark: String) -> [Character: Color] {
        ["c": Color(hex: light), "b": Color(hex: mid), "a": Color(hex: dark), "W": .white]
    }

    static let treasures: [MoonRock] = [
        MoonRock(id: "gold_coin", name: "Gold Coin", rarity: .rare, palette: shades("FFF0A0", "F2C230", "B8860B"), rows: coin),
        MoonRock(id: "silver_coin", name: "Silver Coin", rarity: .rare, palette: shades("FFFFFF", "C8CCD8", "8A8E9C"), rows: coin),
        MoonRock(id: "amethyst", name: "Amethyst", rarity: .rare, palette: shades("E2C4FF", "A65CF0", "6A2CB0"), rows: brilliant),
        MoonRock(id: "topaz", name: "Topaz", rarity: .rare, palette: shades("FFE0B0", "FF9A3D", "C0601A"), rows: stepCut),
        MoonRock(id: "ruby", name: "Ruby", rarity: .epic, palette: shades("FFB4B4", "E8303A", "981C24"), rows: brilliant),
        MoonRock(id: "sapphire", name: "Sapphire", rarity: .epic, palette: shades("BFE2FF", "3C7FD8", "1E4A9A"), rows: brilliant),
        MoonRock(id: "emerald", name: "Emerald", rarity: .epic, palette: shades("C4FFC0", "3CB44A", "1E7A2C"), rows: stepCut),
        MoonRock(id: "pearl", name: "Pearl", rarity: .epic, palette: shades("FFFFFF", "F4E8F0", "C8B4C4"), rows: round),
        MoonRock(id: "diamond", name: "Diamond", rarity: .legendary, palette: shades("FFFFFF", "D8F4FF", "8CCCE8"), rows: brilliant),
    ]
}

/// The Treasure Detector, held where the finger is: a coil on a stick with a light that goes green, yellow, red
/// as it gets closer.
struct MetalDetector: View {
    /// 0 far ... 1 right on top of it.
    var closeness: Double

    var body: some View {
        let light = closeness > 0.75 ? Color(hex: "E83A2A") : closeness > 0.4 ? Color(hex: "F2C230") : Color(hex: "70D63C")
        PixelSprite(rows: Self.rows, palette: [
            "K": Color.ink, "G": Color(hex: "8A8E9C"), "g": Color(hex: "C8CCD8"), "B": Color(hex: "3C7FD8"),
            "L": light, "R": Color(hex: "241C29"),
        ])
        .aspectRatio(14 / 20, contentMode: .fit)
    }

    static let rows = [
        "........KKKK..",
        "........KLLK..",
        "........KBBK..",
        "........KBBK..",
        ".........KgK..",
        ".........KgK..",
        "........KgK...",
        "........KgK...",
        ".......KgK....",
        ".......KgK....",
        "......KgK.....",
        "......KgK.....",
        ".....KgK......",
        ".....KgK......",
        "..KKKKKKKKK...",
        ".KGgggggggGK..",
        "KGRRRRRRRRRGK.",
        "KGRRRRRRRRRGK.",
        ".KGGGGGGGGGK..",
        "..KKKKKKKKK...",
    ]
}

/// Treasure Detector mode: drag a finger around the room to sweep the detector. It beeps faster (and its light
/// warms up) the closer it gets to the buried treasure; right on top of it, the treasure is dug up.
struct DetectorLayer: View {
    /// Where the treasure is buried (nil: nothing buried right now).
    let spot: CGPoint?
    let active: Bool
    let space: String
    /// Where the detector is (nil while not touching).
    @Binding var at: CGPoint?
    let onFound: (CGPoint) -> Void

    @State private var beeper: Task<Void, Never>?

    /// How near the detector is to the treasure: 0 far ... 1 on top of it.
    static func closeness(_ at: CGPoint?, _ spot: CGPoint?) -> Double {
        guard let at, let spot else { return 0 }
        return max(0, 1 - hypot(at.x - spot.x, at.y - spot.y) / 260)
    }
    /// This close (in points) and it's found.
    static let digRadius: CGFloat = 34

    var body: some View {
        ZStack {
            if active {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .named(space))
                            .onChanged { v in
                                at = v.location
                                if beeper == nil { startBeeping() }
                                if let spot, hypot(v.location.x - spot.x, v.location.y - spot.y) < Self.digRadius {
                                    stop()
                                    onFound(spot)
                                }
                            }
                            .onEnded { _ in stop() }
                    )
                    .accessibilityElement()
                    .accessibilityIdentifier("detector.area")
                    .accessibilityValue(spot == nil ? "empty" : "buried")
                if ProcessInfo.processInfo.arguments.contains("-uiTesting"), let spot {
                    // Where it's buried, for UI tests only.
                    Color.clear.frame(width: 2, height: 2).position(spot)
                        .accessibilityElement().accessibilityIdentifier("detector.spot")
                }
            }
        }
        .onChange(of: active) { _, on in if !on { stop() } }
        .onDisappear { stop() }
    }

    private func stop() {
        beeper?.cancel()
        beeper = nil
        at = nil
    }

    /// Beeps about once a second far away, up to ten times a second right next to it.
    private func startBeeping() {
        beeper = Task { @MainActor in
            while !Task.isCancelled {
                let c = Self.closeness(at, spot)
                Sounds.shared.play(.beep, volume: Float(0.25 + 0.5 * c))
                if c > 0.6 { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                try? await Task.sleep(for: .seconds(0.95 - 0.85 * c))
            }
        }
    }
}
