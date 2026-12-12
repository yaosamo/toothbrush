import SwiftUI

/// A rare rock found in a gift on the Moon. Kept in the museum. Drawn from a 12×12 grid ("K" is the outline).
struct MoonRock: Identifiable {
    let id: String
    let name: String
    let rarity: Rarity
    let palette: [Character: Color]
    let rows: [String]
    /// Optional alternate facet colors for blinking/shimmering gemstones.
    var blink: [Character: Color] = [:]

    static func find(_ id: String) -> MoonRock? { byID[id] }
    private static let byID = Dictionary(uniqueKeysWithValues: (all + diggable + gems).map { ($0.id, $0) })

    static let all: [MoonRock] = [
        MoonRock(id: "moon_pebble", name: "Moon Pebble", rarity: .rare,
                 palette: ["a": Color(hex: "8E8E9C"), "b": Color(hex: "B4B4C2"), "c": Color(hex: "D8D8E4"), "d": Color(hex: "6A6A78")],
                 rows: [
            "............",
            "....KKKK....",
            "..KKbbbbKK..",
            ".KbbcccbbbK.",
            ".KbccbbbbdK.",
            "KbbcbbdbbbdK",
            "KbbbbbbbbddK",
            "KbdbbbbbdbdK",
            ".KbbbbbbbddK",
            ".KdbbbbbdddK",
            "..KKddddKKK.",
            "....KKKK....",
                 ]),
        MoonRock(id: "crater_crystal", name: "Crater Crystal", rarity: .rare,
                 palette: ["a": Color(hex: "3C7FD8"), "b": Color(hex: "6EAAFA"), "c": Color(hex: "BFE2FF"), "d": Color(hex: "8E8E9C")],
                 rows: [
            "......K.....",
            ".....KcK....",
            "....KcbK.K..",
            "..K.KcbaKcK.",
            ".KcKKcbaKbK.",
            ".KcbKcbaKbK.",
            ".KbaKbbaKaK.",
            "..KaKbaaKK..",
            "KKKKKKKKKKKK",
            "KddddddddddK",
            ".KddddddddK.",
            "..KKKKKKKK..",
                 ]),
        MoonRock(id: "starlight_opal", name: "Starlight Opal", rarity: .epic,
                 palette: ["a": Color(hex: "FFB8E6"), "b": Color(hex: "B8F0FF"), "c": Color(hex: "FFFFFF"), "d": Color(hex: "C8B8FF")],
                 rows: [
            "............",
            "....KKKK....",
            "..KKabbdKK..",
            ".KadbcbbadK.",
            ".KbbccabbdK.",
            "KdabcbbdaabK",
            "KbbabddabbcK",
            "KadbbacbddaK",
            ".KbdaabbdbK.",
            ".KabbdcabaK.",
            "..KKdbbaKK..",
            "....KKKK....",
                 ]),
        MoonRock(id: "lunar_geode", name: "Lunar Geode", rarity: .epic,
                 palette: ["a": Color(hex: "8E8E9C"), "b": Color(hex: "6A6A78"), "c": Color(hex: "9B5CF0"), "d": Color(hex: "D8B8FF"), "e": Color(hex: "FFFFFF")],
                 rows: [
            "............",
            "...KKKKKK...",
            "..KaaaaaaK..",
            ".KaKKKKKKaK.",
            ".KaKccdcKbK.",
            "KaKcdeddcKbK",
            "KaKdcddecKbK",
            "KaKcddcdcKbK",
            ".KaKcdccKbK.",
            ".KbaKKKKbbK.",
            "..KbbbbbbK..",
            "...KKKKKK...",
                 ]),
        MoonRock(id: "moon_pearl", name: "Moon Dust Pearl", rarity: .rare,
                 palette: ["a": Color(hex: "E8E4F0"), "b": Color(hex: "FFFFFF"), "c": Color(hex: "C8C4D8"), "d": Color(hex: "A8A4BC")],
                 rows: [
            "............",
            "............",
            "....KKKK....",
            "...KbbaaK...",
            "..KbbaaacK..",
            "..KbaaaacK..",
            "..KaaaaccK..",
            "..KaaacccK..",
            "...KaccdK...",
            "....KKKK....",
            "............",
            "............",
                 ]),
        MoonRock(id: "glow_moonstone", name: "Glowing Moonstone", rarity: .epic,
                 palette: ["a": Color(hex: "5FD8C8"), "b": Color(hex: "A8FFF0"), "c": Color(hex: "FFFFFF"), "d": Color(hex: "2E9A90")],
                 rows: [
            "............",
            ".....KK.....",
            "....KbbK....",
            "...KbccbK...",
            "..KabcbbaK..",
            "..KabbbbaK..",
            ".KaabbbaadK.",
            ".KdaaaaaddK.",
            ".KddaaadddK.",
            "..KddddddK..",
            "...KKKKKK...",
            "............",
                 ]),
        MoonRock(id: "comet_shard", name: "Comet Shard", rarity: .legendary,
                 palette: ["a": Color(hex: "BFE2FF"), "b": Color(hex: "FFFFFF"), "c": Color(hex: "FF8A3D"), "d": Color(hex: "FFE25A"), "e": Color(hex: "6EAAFA")],
                 rows: [
            "...........K",
            "..........Kb",
            ".........Kba",
            "..KKKK..Kbae",
            ".KbbaaKKbaeK",
            "KbbaaaebaeK.",
            "KbaaaeeaeK..",
            ".KaaeeeeK...",
            "..KcdeeK....",
            ".KcdcKK.....",
            "KcdcK.......",
            "KKK.........",
                 ]),
        MoonRock(id: "rainbow_meteorite", name: "Rainbow Meteorite", rarity: .legendary,
                 palette: ["a": Color(hex: "E84A5A"), "b": Color(hex: "FF8A3D"), "c": Color(hex: "FFE25A"), "d": Color(hex: "5CC870"), "e": Color(hex: "3C7FD8"), "f": Color(hex: "9B5CF0")],
                 rows: [
            "............",
            "....KKKK....",
            "..KKaaaaKK..",
            ".KaaabbbbaK.",
            ".KbbbccccbK.",
            "KbccccdddccK",
            "KcdddddeeddK",
            "KdeeeeeffeeK",
            ".KeffffffeK.",
            ".KffKKKffK..",
            "..KKK..KK...",
            "............",
                 ]),
    ]
}

/// A moon rock's picture. Epic, legendary, and blinking gems twinkle.
struct MoonRockView: View {
    let rock: MoonRock
    var size: CGFloat = 32
    var sparkle = true

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.45)) { ctx in
            let tick = Int(ctx.date.timeIntervalSinceReferenceDate / 0.45)
            let blinking = sparkle && !rock.blink.isEmpty && tick % 2 == 1
            var palette = rock.palette
            if blinking {
                for (k, v) in rock.blink { palette[k] = v }
            }
            palette["K"] = Color.ink
            return PixelSprite(rows: rock.rows, palette: palette)
                .frame(width: size, height: size)
                .overlay(alignment: .topTrailing) {
                    if sparkle, rock.rarity >= .epic {
                        let on = tick % 3 != 0
                        PixelIconView(icon: .sparkle, size: size * 0.4)
                            .opacity(on ? 1 : 0.2)
                            .offset(x: size * 0.1, y: -size * 0.1)
                    }
                }
        }
    }
}
