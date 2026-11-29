import SwiftUI
import UIKit

/// The pet wearing its outfit. Placeholder pixel blob until the real character arrives:
/// drop sprites named `pet_happy`, `pet_okay`, `pet_uneasy`, `pet_angry` (or just `pet`) into Assets.xcassets
/// and they're used automatically.
struct PetView: View {
    let mood: PetMood
    var headgear: Item?
    var shirt: Item?
    var bottoms: Item?
    var accessory: Item?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                sprite
                if let headgear {
                    ItemIcon(item: headgear, size: w * 0.42).offset(y: -w * 0.5)
                }
                if let accessory {
                    ItemIcon(item: accessory, size: w * 0.32).offset(x: w * 0.48, y: w * 0.12)
                }
            }
            .frame(width: w, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private var sprite: some View {
        if let name = ["pet_\(mood.rawValue)", "pet"].first(where: { UIImage(named: $0) != nil }) {
            Image(name).interpolation(.none).resizable().scaledToFit()
        } else {
            PixelSprite(rows: Self.rows(mood), palette: palette)
        }
    }

    private var palette: [Character: Color] {
        [
            "o": .ink,
            "b": mood == .angry ? Color(hex: "F28A7A") : Color(hex: "8FD8A8"),
            "w": shirt?.tint ?? Color(hex: "E8FFF0"),
            "p": bottoms?.tint ?? (mood == .angry ? Color(hex: "F28A7A") : Color(hex: "8FD8A8")),
            "e": .ink,
            "m": Color(hex: "C83A4A"),
            "c": Color(hex: "F59AB0"),
        ]
    }

    static func rows(_ mood: PetMood) -> [String] {
        let eyes: [String], mouth: String
        switch mood {
        case .happy:
            eyes = [".obbbbbbbbbbbbo.", ".obbeebbbbeebbo.", ".obebbebbebbebo."]
            mouth = ".obcbbmmmmbbcbo."
        case .okay:
            eyes = [".obbbbbbbbbbbbo.", ".obbebbbbbbebbo.", ".obbebbbbbbebbo."]
            mouth = ".obbbbbmmbbbbbo."
        case .uneasy:
            eyes = [".obbbbbbbbbbbbo.", ".obbeebbbbeebbo.", ".obbbbbbbbbbbbo."]
            mouth = ".obbbbmbbmbbbbo."
        case .angry:
            eyes = [".obeebbbbbbeebo.", ".obbbeebbeebbbo.", ".obbbebbbbebbbo."]
            mouth = ".obbbbmmmmbbbbo."
        }
        return [
            "................",
            ".....oooooo.....",
            "...oobbbbbboo...",
            "..obbbbbbbbbbo..",
        ] + eyes + [
            ".obbbbbbbbbbbbo.",
            mouth,
            ".obbbwwwwwwbbbo.",
            "obbbwwwwwwwwbbbo",
            "obbbwwwwwwwwbbbo",
            ".obppppppppppbo.",
            "..oppppppppppo..",
            "...oppo..oppo...",
            "....oo....oo....",
        ]
    }
}

struct PoopView: View {
    var angry: Bool
    var body: some View {
        PixelSprite(rows: [
            "....oo....",
            "...obbo...",
            "..obbbbo..",
            "..oobbbo..",
            ".obbbbbbo.",
            "obbhbbbbbo",
            "obbbbbbhbo",
            ".oooooooo.",
        ], palette: ["o": .ink, "b": Color(hex: "8A5A34"), "h": Color(hex: "B8804A")])
        .overlay(alignment: .top) {
            if angry { Text("〰️").font(.system(size: 14)).offset(y: -14) }
        }
    }
}

struct GiftBoxView: View {
    var body: some View {
        PixelSprite(rows: [
            "...oo..oo...",
            "..oyyooyyo..",
            "...oyyyyo...",
            "oooooyyooooo",
            "orrrryyrrrro",
            "orrrryyrrrro",
            "oooooooooooo",
            ".orrryyrrro.",
            ".orrryyrrro.",
            ".orrryyrrro.",
            ".oooooooooo.",
        ], palette: ["o": .ink, "r": Color(hex: "E84A5A"), "y": Color(hex: "F2C230")])
    }
}
