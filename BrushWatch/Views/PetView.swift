import SwiftUI
import UIKit

/// The pet: a chibi pixel panda (big head, tiny body) wearing its outfit.
/// Drawn from text grids; drop images named `pet_<mood>` or `pet` into Assets.xcassets to replace it.
struct PetView: View {
    let mood: PetMood
    var headgear: Item?
    var shirt: Item?
    var bottoms: Item?
    var accessory: Item?
    /// In the air (jumping/flipping): tucks the legs up.
    var airborne = false
    /// Brief closed-eye grin (after eating). Otherwise the eyes are always open.
    var cheering = false
    /// A worn item that's being dragged off: drawn invisible but kept in place, so its drag gesture keeps running.
    var lifted: ItemCategory?
    /// Worn items can be grabbed and dragged off. Positions are in the home coordinate space.
    var onGrab: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?
    var onRelease: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            // The sprite is fitted by height: one sprite pixel, and the left edge of the drawing.
            let px = geo.size.height / CGFloat(Panda.height)
            let ox = (w - px * CGFloat(Panda.width)) / 2
            ZStack {
                sprite
                if let shirt {
                    grabArea(.shirt, item: shirt)
                        .frame(width: 14 * px, height: 4 * px)
                        .position(x: ox + 11 * px, y: 19 * px)
                }
                if let bottoms {
                    grabArea(.bottoms, item: bottoms)
                        .frame(width: 14 * px, height: 4 * px)
                        .position(x: ox + 11 * px, y: 23 * px)
                }
                if let headgear {
                    ItemIcon(item: headgear, size: w * 0.42)
                        .opacity(lifted == .headgear ? 0 : 1)
                        .grabbable(.headgear, onGrab: onGrab, onRelease: onRelease)
                        .offset(y: -w * 0.5)
                }
                if let accessory {
                    ItemIcon(item: accessory, size: w * 0.32)
                        .opacity(lifted == .accessory ? 0 : 1)
                        .grabbable(.accessory, onGrab: onGrab, onRelease: onRelease)
                        .offset(x: w * 0.42, y: w * 0.2)
                }
            }
            .frame(width: w, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    /// Invisible touch area over a tinted clothing region.
    private func grabArea(_ slot: ItemCategory, item: Item) -> some View {
        Color.clear.contentShape(Rectangle())
            .grabbable(slot, onGrab: onGrab, onRelease: onRelease)
    }

    @ViewBuilder
    private var sprite: some View {
        if let name = ["pet_\(mood.rawValue)", "pet"].first(where: { UIImage(named: $0) != nil }) {
            Image(name).interpolation(.none).resizable().scaledToFit()
        } else {
            // Bob one pixel while idle.
            TimelineView(.periodic(from: .now, by: 0.15)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let bob = airborne ? 0 : (sin(t * 4) > 0.3 ? 1 : 0)
                PixelLayers(width: Panda.width, height: Panda.height, palette: palette,
                            layers: Panda.layers(head: cheering ? Panda.headHappy : Panda.head(for: mood),
                                                 airborne: airborne, bob: bob))
            }
        }
    }

    private var palette: [Character: Color] {
        var p = Panda.palette
        // Clothing regions: torso ("S") and hips/upper legs ("Q", "q") show fur unless something is worn.
        let shirt = lifted == .shirt ? nil : shirt
        let bottoms = lifted == .bottoms ? nil : bottoms
        p["S"] = shirt?.tint ?? Panda.palette["W"]
        p["Q"] = bottoms?.tint ?? Panda.palette["W"]
        p["q"] = bottoms?.tint ?? Panda.palette["B"]
        return p
    }
}

private extension View {
    /// Drag to take a worn item off the pet.
    func grabbable(_ slot: ItemCategory,
                   onGrab: ((ItemCategory, CGPoint, CGPoint) -> Void)?,
                   onRelease: ((ItemCategory, CGPoint, CGPoint) -> Void)?) -> some View {
        gesture(
            DragGesture(minimumDistance: 6, coordinateSpace: .named(HomeView.space))
                .onChanged { onGrab?(slot, $0.location, $0.startLocation) }
                .onEnded { onRelease?(slot, $0.location, $0.startLocation) }
        )
        .accessibilityElement()
        .accessibilityIdentifier("worn.\(slot.rawValue)")
        .accessibilityAddTraits(.isButton)
    }
}

/// The panda's pixel grids. Original character, drawn in a chibi style: 22×17 head over a 16×11 body.
enum Panda {
    static let width = 22, height = 27

    static let palette: [Character: Color] = [
        "K": Color(hex: "241C29"), // outline
        "B": Color(hex: "3C3447"), // black fur
        "b": Color(hex: "574C66"), // black fur highlight
        "Z": Color(hex: "0A070F"), // pupil
        "W": Color(hex: "FFFDF7"), // white fur
        "w": Color(hex: "EEE8DF"), // white fur shade
        "s": Color(hex: "D4CBD9"), // chin shadow
        "E": .white,               // eye sparkle
        "P": Color(hex: "FF9EB5"), // blush
        "p": Color(hex: "FF6E91"), // tongue
        "N": Color(hex: "2E222E"), // nose
    ]

    static func head(for mood: PetMood) -> [String] {
        switch mood {
        case .happy, .okay: headSparkly
        case .uneasy: headWorried
        case .angry: headAngry
        }
    }

    /// Body, arms and head stacked like the original: head overlaps the shoulders.
    static func layers(head: [String], airborne: Bool, bob: Int) -> [PixelLayers.Layer] {
        let top = 1 - bob
        let arm = ["KKKK", "KBBK", "KBBK", "KKKK"]
        let armY = airborne ? top + 14 : top + 16
        return [
            .init(rows: airborne ? bodyJump : body, x: 3, y: top + 15),
            .init(rows: arm, x: 2, y: armY),
            .init(rows: arm, x: 16, y: armY),
            .init(rows: head, x: 0, y: top),
        ]
    }

    static let headSparkly = [
        "..KKKK..........KKKK..",
        ".KBBBBK........KBBBBK.",
        ".KBbBBKKKKKKKKKKBBbBK.",
        ".KBBBKWWWWWWWWWWKBBBK.",
        "..KKWWWWWWWWWWWWWWKK..",
        ".KWWWWWWWWWWWWWWWWWWK.",
        "KWWWBBBBWWWWWWBBBBWWWK",
        "KWWBBEEEBWWWWBEEEBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWPBBEZZBWWWWBZZEBBPWK",
        "KWPBBBBBWKKKKWBBBBBPWK",
        "KwPPWWWWWWNNWWWWWWPPwK",
        ".KwWWWWWWKppKWWWWWWwK.",
        "..KsWWWWWWWWWWWWWWsK..",
        "...KKssWWWWWWWWssKK...",
        ".....KKKKKKKKKKKK.....",
    ]

    /// Closed-eye grin, shown for a moment after eating.
    static let headHappy = [
        "..KKKK..........KKKK..",
        ".KBBBBK........KBBBBK.",
        ".KBbBBKKKKKKKKKKBBbBK.",
        ".KBBBKWWWWWWWWWWKBBBK.",
        "..KKWWWWWWWWWWWWWWKK..",
        ".KWWWWWWWWWWWWWWWWWWK.",
        ".KWWWWWWWWWWWWWWWWWWK.",
        "KWWWBBBBWWWWWWBBBBWWWK",
        "KWWBBKKBBWWWWBBKKBBWWK",
        "KWWBKBBKBWWWWBKBBKBWWK",
        "KWWBBBBBBWWWWBBBBBBWWK",
        "KWPBBBBBWKKKKWBBBBBPWK",
        "KwPPWWWWWWNNWWWWWWPPwK",
        ".KwWWWWWKppppKWWWWwwK.",
        "..KsWWWWWWKKWWWWWWsK..",
        "...KKssWWWWWWWWssKK...",
        ".....KKKKKKKKKKKK.....",
    ]

    /// Both eyes open, wavy worried mouth, for "uneasy" (there's poop nearby).
    static let headWorried = [
        "..KKKK..........KKKK..",
        ".KBBBBK........KBBBBK.",
        ".KBbBBKKKKKKKKKKBBbBK.",
        ".KBBBKWWWWWWWWWWKBBBK.",
        "..KKWWWWWWWWWWWWWWKK..",
        ".KWWWWWWWWWWWWWWWWWWK.",
        "KWWWBBBBWWWWWWBBBBWWWK",
        "KWWBBEEEBWWWWBEEEBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWPBBEZZBWWWWBZZEBBPWK",
        "KWPBBBBBWKKKKWBBBBBPWK",
        "KwPPWWWWWWNNWWWWWWPPwK",
        ".KwWWWWWKWKKWKWWWWWwK.",
        "..KsWWWWWWWWWWWWWWsK..",
        "...KKssWWWWWWWWssKK...",
        ".....KKKKKKKKKKKK.....",
    ]

    /// Angled brows and a frown.
    static let headAngry = [
        "..KKKK..........KKKK..",
        ".KBBBBK........KBBBBK.",
        ".KBbBBKKKKKKKKKKBBbBK.",
        ".KBBBKWWWWWWWWWWKBBBK.",
        "..KKWWWWWWWWWWWWWWKK..",
        ".KWWKKKWWWWWWWWKKKWWK.",
        "KWWWBBBKKWWWWKKBBBWWWK",
        "KWWBBBBBBWWWWBBBBBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWWBBEZZBWWWWBZZEBBWWK",
        "KWPBBBBBBWWWWBBBBBBPWK",
        "KWPBBBBBWKKKKWBBBBBPWK",
        "KwPPWWWWWWNNWWWWWWPPwK",
        ".KwWWWWWWKKKKWWWWWWwK.",
        "..KsWWWWWKWWKWWWWWsK..",
        "...KKssWWWWWWWWssKK...",
        ".....KKKKKKKKKKKK.....",
    ]

    /// S = torso (shirt), Q/q = hips and upper legs (pants). Fur when nothing is worn.
    static let body = [
        "...KKBBBBBBKK...",
        "..KBBbSSSSbBBK..",
        ".KBBBSSSSSSBBBK.",
        ".KKBSSSSSSSSBKK.",
        "..KBSSSSSSSSBK..",
        "..KQQQQQQQQQQK..",
        "..KQQQQQQQQQQK..",
        "...KqqqKKqqqK...",
        "...KBBK..KBBK...",
        "...KBBK..KBBK...",
        "...KKKK..KKKK...",
    ]

    static let bodyJump = [
        "...KKBBBBBBKK...",
        "..KBBbSSSSbBBK..",
        ".KBBBSSSSSSBBBK.",
        ".KKBSSSSSSSSBKK.",
        "..KBSSSSSSSSBK..",
        "..KQQQQQQQQQQK..",
        "..KQQQQQQQQQQK..",
        ".KqqqK.KK.KqqqK.",
        ".KBBK......KBBK.",
        ".KKKK......KKKK.",
    ]
}

/// Several pixel grids drawn on one grid, later layers on top. '.' and unknown characters are transparent.
struct PixelLayers: View {
    struct Layer {
        let rows: [String]
        let x: Int
        let y: Int
    }

    let width: Int
    let height: Int
    let palette: [Character: Color]
    let layers: [Layer]

    var body: some View {
        Canvas { ctx, size in
            let px = min(size.width / CGFloat(width), size.height / CGFloat(height))
            let ox = (size.width - px * CGFloat(width)) / 2, oy = size.height - px * CGFloat(height)
            for layer in layers {
                for (y, row) in layer.rows.enumerated() {
                    for (x, ch) in row.enumerated() {
                        guard let c = palette[ch] else { continue }
                        let rect = CGRect(x: ox + CGFloat(layer.x + x) * px, y: oy + CGFloat(layer.y + y) * px,
                                          width: px + 0.5, height: px + 0.5)
                        ctx.fill(Path(rect), with: .color(c))
                    }
                }
            }
        }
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
