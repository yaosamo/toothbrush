import SwiftUI

/// What the Treasure Detector digs up (treasure, and fossils and seashells in the right places) and the hidden
/// gemstones, all kept in the museum next to the moon rock (same 12×12 pixel grids). Something new is buried
/// after every brushing until everything has been found. Most of the art is in `MuseumPieces.swift`.
extension MoonRock {
    var isTreasure: Bool { Self.treasures.contains { $0.id == id } }
    var isFossil: Bool { Self.fossils.contains { $0.id == id } }
    var isShell: Bool { Self.shells.contains { $0.id == id } }
    /// Everything the detector can find.
    static let diggable = treasures + fossils + shells

    /// What's buried in a place: seashells by the sea, fossils in wild places, treasure everywhere else.
    static func buried(in location: String?) -> [MoonRock] {
        switch location {
        case "loc_beach", "loc_beach_night", "loc_underwater", "loc_pirate_ship": shells
        case "loc_forest", "loc_forest_night", "loc_volcano", "loc_jungle_ruins", "loc_winter": fossils
        default: treasures
        }
    }

    var isGem: Bool { Self.gems.contains { $0.id == id } }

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
    ] + newTreasures

    /// 30 gemstones hidden around the game (see `GemSpot`): in a laser hole, out of the toy piano, the tractor,
    /// the kung fu dummy, a blasted ship wave. Tap one to send it to the museum. Some twinkle (`blink`).
    static let gems: [MoonRock] = [
        MoonRock(id: "gem_gold_bullion", name: "Gold Brick", rarity: .rare,
                 palette: ["a": Color(hex: "B87A14"), "b": Color(hex: "F2BD2E"), "c": Color(hex: "FFF099"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "............",
            "..KKKKKKKK..",
            ".KccccccccK.",
            "KcWccccccbbK",
            "KbbbbbbbbbaK",
            "KbbbccbbbbaK",
            "KbbbbbbbbbaK",
            "KbaaaaaaaaaK",
            ".KKKKKKKKKK.",
            "............",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFF099"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_rainbow_prism", name: "Rainbow Prism", rarity: .legendary,
                 palette: ["r": Color(hex: "FF4D6D"), "o": Color(hex: "FF9F1C"), "y": Color(hex: "FFE047"), "g": Color(hex: "4CE07A"), "b": Color(hex: "38B6FF"), "p": Color(hex: "A66CFF"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KrrK....",
            "....KWrK....",
            "...KroooK...",
            "...KoooyK...",
            "..KoyyyygK..",
            "..KyygggbK..",
            ".KggbbbbpK..",
            ".KbbppppppK.",
            "KpppppppppK.",
            ".KKKKKKKKKK.",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFE047"), "y": Color(hex: "FFFFFF"), "b": Color(hex: "A8F0FF")]),
        MoonRock(id: "gem_sky_teardrop", name: "Sky Drop", rarity: .epic,
                 palette: ["a": Color(hex: "2A82C9"), "b": Color(hex: "64C8FF"), "c": Color(hex: "C2EEFF"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KccK....",
            "....KcWK....",
            "...KccbbK...",
            "..KccbbbbK..",
            "..KcWbbbbK..",
            ".KccbbbbbaK.",
            ".KbbbbbbbaK.",
            ".KbbbbbaaaK.",
            "..KbbbaaaK..",
            "...KKKKKK...",
            "............"
                 ],
                 blink: ["W": Color(hex: "C2EEFF"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_gold_obsidian", name: "Gold Obsidian", rarity: .epic,
                 palette: ["a": Color(hex: "1A1424"), "b": Color(hex: "322842"), "c": Color(hex: "52446B"), "g": Color(hex: "F5C236"), "W": Color(hex: "FFF3A8")],
                 rows: [
            "...KKKK.....",
            "..KbbbgKK...",
            ".KbbgWbbbK..",
            "KbbgbbabbbK.",
            "KbgabbabggK.",
            "KbaagggWbaK.",
            "KbaabbbgaaK.",
            ".KbaabgaaaK.",
            ".KaaagaaKK..",
            "..KKgWaK....",
            "....KKKK....",
            "............"
                 ],
                 blink: ["g": Color(hex: "FFF3A8"), "W": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_star_citrine", name: "Sunburst Star", rarity: .epic,
                 palette: ["a": Color(hex: "C97A10"), "b": Color(hex: "FFAE2B"), "c": Color(hex: "FFE46B"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KccK....",
            "....KcWK....",
            "...KccbbK...",
            ".KKccbbbKK..",
            "KccWbbbbbaK.",
            ".KKbbbbbaKK.",
            "...KbbbaK...",
            "....KbaK....",
            "....KaaK....",
            ".....KK.....",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFE46B"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_heart_rose", name: "Heart Quartz", rarity: .epic,
                 palette: ["a": Color(hex: "B8285C"), "b": Color(hex: "FF5C93"), "c": Color(hex: "FFB3CE"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "..KKK..KKK..",
            ".KccK..KbbK.",
            "KcWcbKKbbbbK",
            "KccbbbbbbbaK",
            "KbbbbbbbbbaK",
            ".KbbbbbbbaK.",
            "..KbbbbbaK..",
            "...KbbbaK...",
            "....KbaK....",
            ".....KK.....",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFB3CE"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_hex_aquamarine", name: "Sky Hexagon", rarity: .rare,
                 palette: ["a": Color(hex: "1E88B8"), "b": Color(hex: "5CE1E6"), "c": Color(hex: "BFFBFF"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "...KKKKKK...",
            "..KccccccK..",
            ".KcWbbbbbbK.",
            "KccbbbbbbbaK",
            "KbbbbccbbbaK",
            "KbbbbbbbbbaK",
            "KbbbbbbbaaaK",
            ".KbbbaaaaaK.",
            "..KaaaaaaK..",
            "...KKKKKK...",
            "............"
                 ],
                 blink: ["W": Color(hex: "BFFBFF")]),
        MoonRock(id: "gem_crystal_cluster", name: "Amethyst Spire", rarity: .epic,
                 palette: ["a": Color(hex: "6A2CB0"), "b": Color(hex: "A65CF0"), "c": Color(hex: "E4C4FF"), "d": Color(hex: "5E566E"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KcWK....",
            "....KcbaK...",
            ".KK.KcbaK.K.",
            "KcbKKcbaKcK.",
            "KcbaKcbaKbK.",
            "KbaaKbbaKaK.",
            ".KaaKbaaKaK.",
            "KKKKKKKKKKKK",
            "KddddddddddK",
            ".KKKKKKKKKK.",
            "............"
                 ],
                 blink: ["W": Color(hex: "E4C4FF"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_fire_opal", name: "Fire Opal", rarity: .legendary,
                 palette: ["a": Color(hex: "C93B2B"), "b": Color(hex: "FF7A24"), "c": Color(hex: "FFE047"), "d": Color(hex: "5CE1E6"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "...KKKKKK...",
            "..KbbccbbK..",
            ".KbWccbbdbK.",
            "KbbbcbdbbbbK",
            "KbbdbbbccbaK",
            "KbbbbccbbbaK",
            "KbaabbbbdbaK",
            ".KaaabbbbaK.",
            "..KaaaaaaK..",
            "...KKKKKK...",
            "............"
                 ],
                 blink: ["c": Color(hex: "FFFFFF"), "d": Color(hex: "FF4D8D"), "W": Color(hex: "5CE1E6")]),
        MoonRock(id: "gem_emerald_pillar", name: "Emerald Pillar", rarity: .rare,
                 palette: ["a": Color(hex: "146B3A"), "b": Color(hex: "2ECC71"), "c": Color(hex: "A8FFCB"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "....KKKK....",
            "...KccbbK...",
            "...KcWbbK...",
            "...KccbaK...",
            "...KcbbaK...",
            "...KcbbaK...",
            "...KcbbaK...",
            "...KcbbaK...",
            "...KbbbaK...",
            "...KbbaaK...",
            "....KKKK....",
            "............"
                 ],
                 blink: ["W": Color(hex: "A8FFCB"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_crescent_moon", name: "Moon Crescent", rarity: .legendary,
                 palette: ["a": Color(hex: "4E7AC7"), "b": Color(hex: "8EC5FF"), "c": Color(hex: "E0F4FF"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KKKK...",
            "...KKccbbK..",
            "..KcWcbKK...",
            ".KccbbK.....",
            ".KcbbaK.....",
            ".KcbbaK.....",
            ".KbbbaK.....",
            ".KbbbaK.....",
            "..KbbaaKK...",
            "...KKaaaaK..",
            ".....KKKK...",
            "............"
                 ],
                 blink: ["W": Color(hex: "8EC5FF"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_trillion_topaz", name: "Gold Trillion", rarity: .rare,
                 palette: ["a": Color(hex: "B86E14"), "b": Color(hex: "FFAE2B"), "c": Color(hex: "FFF099"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            ".KKKKKKKKKK.",
            "KccccccccccK",
            "KcWbbbbbbbaK",
            ".KccbbbbbaK.",
            "..KbbbbbaK..",
            "..KbbcbbaK..",
            "...KbbbaK...",
            "....KbaK....",
            "....KaaK....",
            ".....KK.....",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFF099")]),
        MoonRock(id: "gem_marquise_jade", name: "Jade Leaf", rarity: .rare,
                 palette: ["a": Color(hex: "1A6B4A"), "b": Color(hex: "3CC47C"), "c": Color(hex: "A6FFD0"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KccK....",
            "...KcWbbK...",
            "..KccbbbbK..",
            "..KcbbbbbaK.",
            "..KbbccbbaK.",
            "..KbbbbbbaK.",
            "..KbbbbbaK..",
            "...KbbbaK...",
            "....KbaK....",
            ".....KK.....",
            "............"
                 ],
                 blink: ["W": Color(hex: "A6FFD0")]),
        MoonRock(id: "gem_cosmic_kite", name: "Cosmic Kite", rarity: .legendary,
                 palette: ["a": Color(hex: "24144D"), "b": Color(hex: "5C2DB8"), "c": Color(hex: "5CE1E6"), "g": Color(hex: "FFE047"), "W": Color(hex: "FFFFFF")],
                 rows: [
            ".....KK.....",
            "....KcbK....",
            "...KcWbbK...",
            "..KbbbbgbK..",
            ".KbbgbbbbaK.",
            "..KbbcbbaK..",
            "..KbbbbbaK..",
            "...KbgbaK...",
            "....KbaK....",
            "....KaaK....",
            ".....KK.....",
            "............"
                 ],
                 blink: ["c": Color(hex: "FFFFFF"), "g": Color(hex: "5CE1E6"), "W": Color(hex: "FFE047")]),
        MoonRock(id: "gem_ruby_cushion", name: "Ruby Brick", rarity: .epic,
                 palette: ["a": Color(hex: "8C1424"), "b": Color(hex: "E62E45"), "c": Color(hex: "FFA3B0"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "..KKKKKKKK..",
            ".KccccccccK.",
            ".KcWbbbbbaK.",
            ".KccbbbbbaK.",
            ".KbbbbbbbaK.",
            ".KbbbbbbbaK.",
            ".KbbbbbbaaK.",
            ".KbaaaaaaaK.",
            "..KKKKKKKK..",
            "............",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFA3B0"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_bismuth_cube", name: "Bismuth Cube", rarity: .legendary,
                 palette: ["a": Color(hex: "FF4D8D"), "b": Color(hex: "FFE047"), "c": Color(hex: "5CE1E6"), "d": Color(hex: "A66CFF"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            ".KKKKKKKKKK.",
            "KaaaaaaaaaaK",
            "KaKKKKKKKKaK",
            "KaKbbbbbbKaK",
            "KaKbKKKKbKaK",
            "KaKbKccKbKaK",
            "KaKbKcWKbKaK",
            "KaKbKKKKbKaK",
            "KaKddddddKaK",
            ".KKKKKKKKKK.",
            "............"
                 ],
                 blink: ["a": Color(hex: "5CE1E6"), "b": Color(hex: "FF4D8D"), "c": Color(hex: "FFE047"), "W": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_turquoise_nugget", name: "Sky Turquoise", rarity: .rare,
                 palette: ["a": Color(hex: "1B8A8F"), "b": Color(hex: "40D9D9"), "c": Color(hex: "B8FFF9"), "d": Color(hex: "6E4B32")],
                 rows: [
            "............",
            "............",
            "...KKKKKK...",
            "..KccbbbbK..",
            ".KccbdcbbbaK",
            "KbbbdcbbbaaK",
            "KbbbdbbbdbaK",
            "KbaabbbddaaK",
            ".KaaabbbdaK.",
            "..KKaaaaaK..",
            "....KKKKK...",
            "............"
                 ],
                 blink: ["c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_honey_amber", name: "Honey Amber", rarity: .epic,
                 palette: ["a": Color(hex: "A84A0A"), "b": Color(hex: "F08C1A"), "c": Color(hex: "FFE066"), "d": Color(hex: "3B2214"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "...KKKKKK...",
            "..KccbbbbK..",
            ".KcWbbbbbaK.",
            ".KbbbdcbbaK.",
            "KbbbdddcbbaK",
            "KbbbbdbbbbaK",
            "KbbbbbbbbbaK",
            ".KbbbbbbaaK.",
            "..KaaaaaaK..",
            "...KKKKKK...",
            "............"
                 ],
                 blink: ["W": Color(hex: "FFE066"), "c": Color(hex: "FFFFFF")]),
        MoonRock(id: "gem_obsidian_shard", name: "Obsidian Blade", rarity: .rare,
                 palette: ["a": Color(hex: "181420"), "b": Color(hex: "332944"), "c": Color(hex: "7D5BA6"), "g": Color(hex: "FFD447")],
                 rows: [
            ".........KK.",
            "........KcK.",
            ".......Kcgb.",
            "......KcbbK.",
            ".....KcbbK..",
            "....KcbbaK..",
            "...KcbbaK...",
            "..KcbbaK....",
            ".KbgbaK.....",
            ".KbaaK......",
            "..KKK.......",
            "............"
                 ],
                 blink: ["g": Color(hex: "FFFFFF"), "c": Color(hex: "B899E8")]),
        MoonRock(id: "gem_aurora_geode", name: "Aurora Geode", rarity: .legendary,
                 palette: ["a": Color(hex: "5C5A6B"), "b": Color(hex: "3E3C4A"), "c": Color(hex: "5CE1E6"), "d": Color(hex: "FF6BD6"), "e": Color(hex: "FFE047"), "W": Color(hex: "FFFFFF")],
                 rows: [
            "...KKKKKK...",
            "..KaaaaaaK..",
            ".KaKKKKKKaK.",
            "KaKccWdddKbK",
            "KaKcdedccKbK",
            "KaKdeWcedKbK",
            "KaKccdeccKbK",
            ".KaKcdccKbK.",
            ".KbaKKKKbbK.",
            "..KbbbbbbK..",
            "...KKKKKK...",
            "............"
                 ],
                 blink: ["c": Color(hex: "FF6BD6"), "d": Color(hex: "FFE047"), "e": Color(hex: "5CE1E6"), "W": Color(hex: "FFFFFF")]),
    ] + newGems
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

/// Where a hidden gemstone can turn up. Each gives at most one gem a day.
enum GemSpot: String, CaseIterable {
    /// Behind the wall: in a laser hole, after a few zaps.
    case laser
    /// Out of the toy piano when a song is played all the way through.
    case piano
    /// Falls off the tractor when it's tapped (sometimes).
    case tractor
    /// Knocked out of the kung fu dummy after a few strikes.
    case dummy
    /// Dropped by the last ship of a wave blasted with the laser.
    case ships
}

/// A gemstone lying in the scene, waiting to be tapped.
struct LooseGem: Identifiable {
    let id = UUID()
    let rock: MoonRock
    let spot: GemSpot
    let at: CGPoint
    /// How far above `at` it starts (it drops and bounces into place); 0 just pops in.
    var falls: CGFloat = 0
}

struct LooseGemView: View {
    let gem: LooseGem
    let onTap: () -> Void
    @State private var landed = false

    var body: some View {
        MoonRockView(rock: gem.rock, size: 34)
            .overlay(alignment: .topTrailing) {
                // Always a glint, so it's easy to spot.
                TimelineView(.periodic(from: .now, by: 0.35)) { ctx in
                    PixelIconView(icon: .sparkle, size: 14)
                        .opacity(Int(ctx.date.timeIntervalSinceReferenceDate / 0.35) % 2 == 0 ? 1 : 0.2)
                }
                .offset(x: 8, y: -8)
            }
            .padding(10)
            .background(Circle().fill(Color.white.opacity(0.35)).blur(radius: 6))
            .contentShape(Rectangle())
            .scaleEffect(landed || gem.falls > 0 ? 1 : 0.1)
            .offset(y: landed ? 0 : -gem.falls)
            .position(gem.at)
            .onTapGesture(perform: onTap)
            .onAppear {
                withAnimation(gem.falls > 0 ? .interpolatingSpring(stiffness: 160, damping: 8) : .spring(response: 0.35, dampingFraction: 0.5)) {
                    landed = true
                }
            }
            .accessibilityElement()
            .accessibilityIdentifier("gem.loose")
            .accessibilityValue(gem.rock.id)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onTap() }
    }
}
