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
    /// Seen from behind (walking away in the museum).
    var facingAway = false
    /// Laser Eyes is on: the eyes glow red.
    var laserEyes = false
    /// A kung fu pose held for a moment (palm out, or leg kicked out).
    var move: Panda.Move?
    /// Brief closed-eye grin (after eating). Otherwise the eyes are always open.
    var cheering = false
    /// Tummy 0...1: the body gets chubby, fat, then huge.
    var fullness: Double = 0
    private var fat: Int { Panda.fatStage(fullness) }
    /// A worn item that's being dragged off: drawn invisible but kept in place, so its drag gesture keeps running.
    var lifted: ItemCategory?
    /// Worn items can be grabbed and dragged off. Positions are in the home coordinate space.
    var onGrab: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?
    var onRelease: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?

    /// Accessories drawn behind the panda's body (backpack, wings, capes, shells, jetpack).
    private static let backAccessories: Set<String> = [
        "acc_backpack", "acc_angel_wings", "acc_super_cape",
        "acc_jetpack", "acc_bat_wings", "acc_butterfly_wings", "acc_dragon_wings",
        "acc_fairy_wings", "acc_snail_shell", "acc_turtle_shell", "acc_wizard_cape",
        "acc_royal_cape", "acc_peacock_wings", "acc_windup_key", "acc_propeller_pack",
        "acc_surfboard", "acc_arrow_quiver"
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            // The sprite is fitted by height: one sprite pixel, and the left edge of the drawing.
            let px = geo.size.height / CGFloat(Panda.height)
            let ox = (w - px * CGFloat(Panda.width)) / 2
            let oy = geo.size.height - px * CGFloat(Panda.height)
            ZStack {
                TimelineView(.periodic(from: .now, by: 0.15)) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    let bob = airborne ? 0 : (sin(t * 4) > 0.3 ? 1 : 0)
                    ZStack {
                        if let accessory, Self.backAccessories.contains(accessory.id), lifted != .accessory {
                            wornOverlay(for: accessory, px: px, ox: ox, oy: oy, bob: bob)
                        }
                        sprite(bob: bob)
                        // Fitted shirts and pants are drawn for the normal body; on a fat panda the
                        // clothes are its colors painted onto the bigger belly instead (see `palette`).
                        if fat == 0, let bottoms, lifted != .bottoms {
                            wornOverlay(for: bottoms, px: px, ox: ox, oy: oy, bob: bob)
                        }
                        if fat == 0, let shirt, lifted != .shirt {
                            wornOverlay(for: shirt, px: px, ox: ox, oy: oy, bob: bob)
                        }
                        if let headgear, lifted != .headgear {
                            wornOverlay(for: headgear, px: px, ox: ox, oy: oy, bob: bob)
                        }
                        if let accessory, !facingAway, !Self.backAccessories.contains(accessory.id), lifted != .accessory {
                            wornOverlay(for: accessory, px: px, ox: ox, oy: oy, bob: bob)
                        }
                    }
                    .frame(width: w, height: geo.size.height)
                }

                // Grabbable hit targets for dragging worn items off the pet (outside TimelineView so gestures stay steady).
                if let shirt {
                    grabArea(.shirt, item: shirt)
                        .frame(width: 14 * px, height: 5 * px)
                        .position(x: ox + 11 * px, y: oy + 19 * px)
                }
                if let bottoms {
                    grabArea(.bottoms, item: bottoms)
                        .frame(width: 14 * px, height: 5 * px)
                        .position(x: ox + 11 * px, y: oy + 23.5 * px)
                }
                if let headgear {
                    grabArea(.headgear, item: headgear)
                        .frame(width: 18 * px, height: 7 * px)
                        .position(x: ox + 11 * px, y: oy + 3 * px)
                }
                if let accessory {
                    let accPos = accessoryGrabPosition(for: accessory.id, ox: ox, oy: oy, px: px)
                    grabArea(.accessory, item: accessory)
                        .frame(width: 10 * px, height: 10 * px)
                        .position(accPos)
                }
            }
            .frame(width: w, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    /// Renders a 28×32 fitted wearable sprite aligned to the 22×27 Panda grid (PAD_X=3, PAD_Y=5).
    @ViewBuilder
    private func wornOverlay(for item: Item, px: CGFloat, ox: CGFloat, oy: CGFloat, bob: Int) -> some View {
        let name = "worn_\(item.id)"
        if UIImage(named: name) != nil {
            Image(name)
                .interpolation(.none)
                .resizable()
                .frame(width: 28 * px, height: 32 * px)
                .position(x: ox + 11 * px, y: oy + (11 - CGFloat(bob)) * px)
                .allowsHitTesting(false)
        }
    }

    private func accessoryGrabPosition(for id: String, ox: CGFloat, oy: CGFloat, px: CGFloat) -> CGPoint {
        switch id {
        case "acc_sunglasses", "acc_monocle", "acc_groucho_glasses", "acc_snorkel_mask",
             "acc_vr_headset", "acc_3d_glasses", "acc_heart_shades", "acc_star_shades":
            return CGPoint(x: ox + 11 * px, y: oy + 9.5 * px)
        case "acc_scarf", "acc_bow_tie", "acc_medal", "acc_gold_chain":
            return CGPoint(x: ox + 11 * px, y: oy + 16.5 * px)
        case "acc_shoulder_nest":
            return CGPoint(x: ox + 2.5 * px, y: oy + 16 * px)
        case "acc_skateboard":
            return CGPoint(x: ox + 11 * px, y: oy + 25.5 * px)
        default: return CGPoint(x: ox + 19.5 * px, y: oy + 16 * px)
        }
    }

    /// Invisible touch area over a worn clothing region.
    private func grabArea(_ slot: ItemCategory, item: Item) -> some View {
        Color.clear.contentShape(Rectangle())
            .grabbable(slot, onGrab: onGrab, onRelease: onRelease)
    }

    @ViewBuilder
    private func sprite(bob: Int) -> some View {
        if let name = ["pet_\(mood.rawValue)", "pet"].first(where: { UIImage(named: $0) != nil }) {
            Image(name).interpolation(.none).resizable().scaledToFit()
        } else {
            // Wider than the panda's frame so a fat belly has room; same pixel size, centered.
            GeometryReader { g in
                let px = g.size.height / CGFloat(Panda.height)
                PixelLayers(width: Panda.canvasWidth, height: Panda.height, palette: palette,
                            layers: Panda.layers(head: facingAway ? Panda.headBack : cheering ? Panda.headHappy : Panda.head(for: mood),
                                                 airborne: airborne, bob: bob, fat: fat, move: move))
                    .frame(width: px * CGFloat(Panda.canvasWidth), height: g.size.height)
                    .position(x: g.size.width / 2, y: g.size.height / 2)
            }
        }
    }

    private var palette: [Character: Color] {
        var p = Panda.palette
        // Fallback tint if a worn overlay asset is missing; otherwise fur shows cleanly underneath fitted art.
        let activeShirt = lifted == .shirt ? nil : shirt
        let activeBottoms = lifted == .bottoms ? nil : bottoms
        let shirtHasOverlay = fat == 0 && (activeShirt.map { UIImage(named: "worn_\($0.id)") != nil } ?? false)
        let bottomsHasOverlay = fat == 0 && (activeBottoms.map { UIImage(named: "worn_\($0.id)") != nil } ?? false)
        p["S"] = shirtHasOverlay ? Panda.palette["W"] : (activeShirt?.tint ?? Panda.palette["W"])
        p["Q"] = bottomsHasOverlay ? Panda.palette["W"] : (activeBottoms?.tint ?? Panda.palette["W"])
        p["q"] = bottomsHasOverlay ? Panda.palette["B"] : (activeBottoms?.tint ?? Panda.palette["B"])
        if laserEyes {
            p["Z"] = Color(hex: "FF2A2A")
            p["E"] = Color(hex: "FFD0C8")
        }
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
    /// Room on each side of the 22-wide panda for the fat bodies (the canvas is `canvasWidth` wide).
    static let margin = 8
    static let canvasWidth = width + 2 * margin

    /// How fat the panda looks for a tummy 0...1: 0 normal, 1 chubby, 2 fat, 3 huge. The head never changes size.
    static func fatStage(_ fullness: Double) -> Int {
        fullness >= 0.95 ? 3 : fullness >= 0.65 ? 2 : fullness >= 0.35 ? 1 : 0
    }

    /// The body for each fat stage, and where it and the arms go (panda coordinates; the head is x 0...21).
    static let fatBodies: [(rows: [String], x: Int, dy: Int, armL: Int, armR: Int, armDy: Int)] = [
        (body, 3, 15, 2, 16, 16),
        (bodyChubby, 1, 15, 0, 18, 16),
        (bodyFat, -3, 14, -4, 22, 15),
        (bodyHuge, -6, 11, -7, 25, 13),
    ]

    /// Body, arms and head stacked like the original: head overlaps the shoulders. In canvas coordinates.
    /// Kung fu poses. Drawn on the normal body; a full (fat) panda just does the motion.
    enum Move { case palm, kick }

    static func layers(head: [String], airborne: Bool, bob: Int, fat: Int = 0, move: Move? = nil) -> [PixelLayers.Layer] {
        let top = 1 - bob
        let arm = ["KKKK", "KBBK", "KBBK", "KKKK"]
        let f = fatBodies[max(0, min(fat, fatBodies.count - 1))]
        let m = margin
        if fat == 0, let move {
            switch move {
            case .palm:
                // Right paw shot straight out, left paw pulled up in guard.
                return [
                    .init(rows: body, x: f.x + m, y: top + f.dy),
                    .init(rows: arm, x: f.armL + m, y: top + f.armDy - 2),
                    .init(rows: armPalm, x: f.armR + m, y: top + f.armDy),
                    .init(rows: head, x: m, y: top),
                ]
            case .kick:
                // Right leg kicked out to the side, both paws up in guard.
                return [
                    .init(rows: bodyKick, x: f.x + m, y: top + f.dy),
                    .init(rows: arm, x: f.armL + m, y: top + f.armDy - 3),
                    .init(rows: arm, x: f.armR + m, y: top + f.armDy - 3),
                    .init(rows: head, x: m, y: top),
                ]
            }
        }
        let jumping = airborne && fat == 0
        let armY = jumping ? top + 14 : top + f.armDy
        return [
            .init(rows: jumping ? bodyJump : f.rows, x: f.x + m, y: top + f.dy),
            .init(rows: arm, x: f.armL + m, y: armY),
            .init(rows: arm, x: f.armR + m, y: armY),
            .init(rows: head, x: m, y: top),
        ]
    }

    /// The right arm straight out with an open paw (Palm Strike).
    static let armPalm = [
        "KKKKKKKKK.",
        "KBBBBBBbBK",
        "KBBBBBBBBK",
        "KKKKKKKKK.",
    ]

    /// Standing on the left leg, the right leg kicked out sideways (High Kick, Flying Kick).
    static let bodyKick = [
        "...KKBBBBBBKK......",
        "..KBBbSSSSbBBK.....",
        ".KBBBSSSSSSBBBK....",
        ".KKBSSSSSSSSBKK....",
        "..KBSSSSSSSSBK.....",
        "..KQQQQQQQQQQKKKKK.",
        "..KQQQQQQQQQQqqBBBK",
        "...KqqqKKKKKKKKBBBK",
        "...KBBK.......KKKK.",
        "...KBBK............",
        "...KKKK............",
    ]

    static let bodyChubby = [
        "....KKKBBBBBBKKK....",
        "..KKBBbSSSSSSbBBKK..",
        ".KBBBSSSSSSSSSSBBBK.",
        "KBBBSSSSSSSSSSSSBBBK",
        "KBBSSSSSSSSSSSSSSBBK",
        "KBBQQQQQQQQQQQQQQBBK",
        ".KQQQQQQQQQQQQQQQQK.",
        "..KqqqqKKKKKKqqqqK..",
        "...KBBBK....KBBBK...",
        "...KBBBK....KBBBK...",
        "...KKKKK....KKKKK...",
    ]

    static let bodyFat = [
        "......KKKBBBBBBBBBBKKK......",
        "...KKKBBbSSSSSSSSSSbBBKKK...",
        "..KBBBBSSSSSSSSSSSSSSBBBBK..",
        ".KBBBSSSSSSSSSSSSSSSSSSBBBK.",
        "KBBBSSSSSSSSSSSSSSSSSSSSBBBK",
        "KBBSSSSSSSSSSSSSSSSSSSSSSBBK",
        "KBBQQQQQQQQQQQQQQQQQQQQQQBBK",
        "KBQQQQQQQQQQQQQQQQQQQQQQQQBK",
        ".KQQQQQQQQQQQQQQQQQQQQQQQQK.",
        "..KKqqqqKKKKKKKKKKKKqqqqKK..",
        "....KBBBBK........KBBBBK....",
        "....KKKKKK........KKKKKK....",
    ]

    /// So full: a giant round belly hanging over tiny feet.
    static let bodyHuge = [
        "........KKKBBBBBBBBBBBBKKK........",
        "....KKKKBBbSSSSSSSSSSSSbBBKKKK....",
        "...KBBBBBSSSSSSSSSSSSSSSSBBBBBK...",
        "..KBBBBSSSSSSSSSSSSSSSSSSSSBBBBK..",
        ".KBBBSSSSSSSSSSSSSSSSSSSSSSSSBBBK.",
        "KBBBSSSSSSSSSSSSSSSSSSSSSSSSSSBBBK",
        "KBBBSSSSSSSSSSSSSSSSSSSSSSSSSSBBBK",
        "KBBBSSSSSSSSSSSSSSSSSSSSSSSSSSBBBK",
        "KBBSSSSSSSSSSSSSSSSSSSSSSSSSSSSBBK",
        "KBBQQQQQQQQQQQQQQQQQQQQQQQQQQQQBBK",
        "KBQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQBK",
        "KBQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQBK",
        ".KQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQK.",
        "..KKKqqqqqKKKKKKKKKKKKKKqqqqqKKK..",
        ".....KKKKKK............KKKKKK.....",
    ]

    /// The back of the head: no face.
    static let headBack = [
        "..KKKK..........KKKK..",
        ".KBBBBK........KBBBBK.",
        ".KBbBBKKKKKKKKKKBBbBK.",
        ".KBBBKWWWWWWWWWWKBBBK.",
        "..KKWWWWWWWWWWWWWWKK..",
        ".KWWWWWWWWWWWWWWWWWWK.",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KWWWWWWWWWWWWWWWWWWWWK",
        "KwWWWWWWWWWWWWWWWWWWwK",
        ".KwWWWWWWWWWWWWWWWWwK.",
        "..KsWWWWWWWWWWWWWWsK..",
        "...KKssWWWWWWWWssKK...",
        ".....KKKKKKKKKKKK.....",
    ]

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
            if angry { PixelIconView(icon: .stink, size: 12).offset(y: -14) }
        }
    }
}

struct GiftBoxView: View {
    /// The big gift every few brushings: rainbow-striped.
    var rainbow = false
    var body: some View {
        if rainbow { rainbowBox } else { normalBox }
    }

    private var rainbowBox: some View {
        PixelSprite(rows: [
            "...oo..oo...",
            "..oyyooyyo..",
            "...oyyyyo...",
            "oooooyyooooo",
            "orrrryyrrrro",
            "oggggyyggggo",
            "oooooooooooo",
            ".obbbyybbbo.",
            ".ovvvyyvvvo.",
            ".occcyyccco.",
            ".oooooooooo.",
        ], palette: ["o": .ink, "r": Color(hex: "E84A5A"), "y": Color(hex: "F2C230"), "g": Color(hex: "5CC870"),
                     "b": Color(hex: "4A8CF0"), "v": Color(hex: "A65CF0"), "c": Color(hex: "FF8A3D")])
    }

    private var normalBox: some View {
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
