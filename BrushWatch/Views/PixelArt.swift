import SwiftUI

/// Small pixel-art icons drawn in the panda's style (ink outline), used instead of emoji everywhere.
enum PixelIcon: CaseIterable {
    case heart, puff, sparkle, star, moon, sun, planet, flame, germ, toothbrush, stink, note

    private static let ink = Color.ink

    var rows: [String] {
        switch self {
        case .heart: [
            ".KK.KK.",
            "KPWKPPK",
            "KPPPPPK",
            ".KPPPK.",
            "..KPK..",
            "...K...",
        ]
        case .puff: [
            "..KKK...",
            ".KWWWKK.",
            "KWWWWWWK",
            "KWWWWWWK",
            ".KKKKKK.",
        ]
        case .note: [
            "...KKKK",
            "...KVVK",
            "...KKVK",
            "...K.KK",
            ".KKK..K",
            "KVVK...",
            "KVVK...",
            ".KK....",
        ]
        case .sparkle: [
            "...Y...",
            "...Y...",
            "..YWY..",
            "YYWWWYY",
            "..YWY..",
            "...Y...",
            "...Y...",
        ]
        case .star: [
            "...K...",
            "..KYK..",
            "KKKYKKK",
            "KYYWYYK",
            ".KYYYK.",
            ".KYKYK.",
            ".KK.KK.",
        ]
        case .moon: [
            "..KKK..",
            ".KYYK..",
            "KYYK...",
            "KYYK...",
            "KYYK...",
            ".KYYK..",
            "..KKK..",
        ]
        case .sun: [
            "...Y...",
            ".Y.K.Y.",
            "..KOK..",
            "YKOOOKY",
            "..KOK..",
            ".Y.K.Y.",
            "...Y...",
        ]
        case .planet: [
            "...KKK...",
            "..KVVVK..",
            "KKKKKKKKK",
            ".KVVVVVK.",
            "..KVVVK..",
            "...KKK...",
        ]
        case .flame: [
            "..K...",
            ".KOK..",
            ".KOOK.",
            "KOYOK.",
            "KOYYOK",
            "KOYYOK",
            ".KOOK.",
            "..KK..",
        ]
        case .germ: [
            ".K..K.K.",
            "..KKKK..",
            ".KGGGGK.",
            "KGEGGEGK",
            "KGZGGZGK",
            "KGGGGGGK",
            ".KGKKGK.",
            "..K..K..",
        ]
        case .toothbrush: [
            "........LLL.",
            "........LTL.",
            "KKKKKKKKKKKK",
            "KOOOOOOOOOOK",
            "KKKKKKKKKKKK",
        ]
        case .stink: [
            ".S.S.S.",
            "S.S.S.S",
            ".S.S.S.",
            "S.S.S.S",
        ]
        }
    }

    var palette: [Character: Color] {
        [
            "K": Self.ink,
            "P": Color(hex: "FF6E91"),
            "W": .white,
            "Y": Color(hex: "F2C230"),
            "V": Color(hex: "A65CF0"),
            "O": Color(hex: "FF8A3D"),
            "G": Color(hex: "70D63C"),
            "E": .white,
            "Z": Self.ink,
            "L": .white,
            "T": Color(hex: "4A8CF0"),
            "S": Color(hex: "8AA05A"),
        ]
    }

    /// The color its particles fly out in.
    var accent: Color {
        switch self {
        case .heart: Color(hex: "FF6E91")
        case .puff: Color(hex: "E8E8F0")
        case .sparkle, .star, .moon, .sun: Color(hex: "F2C230")
        case .planet, .note: Color(hex: "A65CF0")
        case .flame: Color(hex: "FF8A3D")
        case .germ: Color(hex: "70D63C")
        case .toothbrush: Color(hex: "4A8CF0")
        case .stink: Color(hex: "8AA05A")
        }
    }
}

/// A pixel icon at a given height (pixels stay crisp).
struct PixelIconView: View {
    let icon: PixelIcon
    var size: CGFloat = 24

    var body: some View {
        PixelSprite(rows: icon.rows, palette: icon.palette)
            .frame(height: size)
    }
}

/// A little particle pop: the icon rises and fades while tiny pixel squares fly outward.
struct EffectBurst: View {
    let icon: PixelIcon
    var size: CGFloat = 40
    @State private var go = false

    private static let directions: [CGSize] = (0..<6).map { i in
        let a = Double(i) / 6 * 2 * .pi + 0.4
        return CGSize(width: cos(a), height: sin(a))
    }

    var body: some View {
        ZStack {
            ForEach(Array(Self.directions.enumerated()), id: \.offset) { i, d in
                Rectangle()
                    .fill(icon.accent)
                    .overlay(Rectangle().stroke(Color.ink, lineWidth: 1))
                    .frame(width: i % 2 == 0 ? 6 : 4, height: i % 2 == 0 ? 6 : 4)
                    .offset(x: go ? d.width * size * 1.1 : 0, y: go ? d.height * size * 1.1 - 10 : 0)
                    .opacity(go ? 0 : 1)
            }
            PixelIconView(icon: icon, size: size)
                .scaleEffect(go ? 1.25 : 0.5)
                .offset(y: go ? -70 : 0)
                .opacity(go ? 0 : 1)
        }
        .onAppear { withAnimation(.easeOut(duration: 1.2)) { go = true } }
        .allowsHitTesting(false)
    }
}
