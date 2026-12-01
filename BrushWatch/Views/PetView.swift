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
    /// Tummy 0...1: the body gets chubby, fat, then huge.
    var fullness: Double = 0
    private var fat: Int { Panda.fatStage(fullness) }
    /// A worn item that's being dragged off: drawn invisible but kept in place, so its drag gesture keeps running.
    var lifted: ItemCategory?
    /// Worn items can be grabbed and dragged off. Positions are in the home coordinate space.
    var onGrab: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?
    var onRelease: ((ItemCategory, _ at: CGPoint, _ from: CGPoint) -> Void)?

    /// Accessories drawn behind the panda's body (backpack, wings, cape).
    private static let backAccessories: Set<String> = [
        "acc_backpack", "acc_angel_wings", "acc_super_cape"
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
                        if let accessory, !Self.backAccessories.contains(accessory.id), lifted != .accessory {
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
                        .position(x: ox + 11 * px, y: oy + (3 - CGFloat(Panda.lift(fat))) * px)
                }
                if let accessory {
                    let accPos = accessoryGrabPosition(for: accessory.id, ox: ox, oy: oy - CGFloat(Panda.lift(fat)) * px, px: px)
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
                .position(x: ox + 11 * px, y: oy + (11 - CGFloat(bob) - CGFloat(Panda.lift(fat))) * px)
                .allowsHitTesting(false)
        }
    }

    private func accessoryGrabPosition(for id: String, ox: CGFloat, oy: CGFloat, px: CGFloat) -> CGPoint {
        switch id {
        case "acc_sunglasses": return CGPoint(x: ox + 11 * px, y: oy + 9.5 * px)
        case "acc_scarf", "acc_bow_tie", "acc_medal": return CGPoint(x: ox + 11 * px, y: oy + 16.5 * px)
        case "acc_skateboard": return CGPoint(x: ox + 11 * px, y: oy + 25.5 * px)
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
            // Bigger than the panda's frame (sideways and upward) so a big belly fits; same pixel size,
            // feet on the frame's bottom edge.
            GeometryReader { g in
                let px = g.size.height / CGFloat(Panda.height)
                let cw = px * CGFloat(Panda.canvasWidth), ch = px * CGFloat(Panda.canvasHeight)
                PixelLayers(width: Panda.canvasWidth, height: Panda.canvasHeight, palette: palette,
                            layers: Panda.layers(head: cheering ? Panda.headHappy : Panda.head(for: mood),
                                                 airborne: airborne, bob: bob, fat: fat))
                    .frame(width: cw, height: ch)
                    .position(x: g.size.width / 2, y: g.size.height - ch / 2)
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
    /// Room around the 22×27 panda for a big belly: on each side, and above (the head rises on a big belly).
    static let margin = 6
    static let extraTop = 7
    static let canvasWidth = width + 2 * margin
    static let canvasHeight = height + extraTop

    /// How fat the panda looks for a tummy 0...1: 0 normal, 1 chubby, 2 fat, 3 huge (about 3× the belly).
    static func fatStage(_ fullness: Double) -> Int {
        fullness >= 0.95 ? 3 : fullness >= 0.65 ? 2 : fullness >= 0.35 ? 1 : 0
    }

    /// Body per fat stage: normal, then round bellies 22×12, 28×15 and 34×18. Centered under the head.
    static let fatBodies: [(rows: [String], x: Int)] = [
        (body, 3),
        (roundBelly(width: 22, height: 12), 0),
        (roundBelly(width: 28, height: 15), -3),
        (roundBelly(width: 34, height: 18), -6),
    ]

    /// How many rows the head rises when sitting on a bigger belly.
    static func lift(_ fat: Int) -> Int { fatBodies[max(0, min(fat, fatBodies.count - 1))].rows.count - body.count }

    /// Body, arms and head, feet on the bottom row. The head is always the same size; it sits on the belly.
    /// In canvas coordinates (`canvasWidth` × `canvasHeight`).
    static func layers(head: [String], airborne: Bool, bob: Int, fat: Int = 0) -> [PixelLayers.Layer] {
        let f = fatBodies[max(0, min(fat, fatBodies.count - 1))]
        let jumping = airborne && fat == 0
        let rows = jumping ? bodyJump : f.rows
        let bodyTop = canvasHeight - f.rows.count - bob
        let headTop = bodyTop - 15
        let m = margin
        let arm = ["KKKK", "KBBK", "KBBK", "KKKK"]
        var out: [PixelLayers.Layer] = [.init(rows: rows, x: f.x + m, y: bodyTop)]
        if fat == 0 {
            let armY = jumping ? bodyTop - 1 : bodyTop + 1
            out += [.init(rows: arm, x: 2 + m, y: armY), .init(rows: arm, x: 16 + m, y: armY)]
        } else {
            // Little paws resting on the big belly.
            let w = f.rows[0].count
            out += [.init(rows: arm, x: f.x + m + 2, y: bodyTop + 3), .init(rows: arm, x: f.x + m + w - 6, y: bodyTop + 3)]
        }
        out.append(.init(rows: head, x: m, y: headTop))
        return out
    }

    /// A round belly: black outline and sides, white top (S, shirt color when dressed),
    /// lower part (Q, pants color), two stubby legs.
    static func roundBelly(width w: Int, height h: Int) -> [String] {
        let legs = 3, eh = h - legs
        let cx = Double(w - 1) / 2, cy = Double(eh - 1) / 2, rx = Double(w) / 2, ry = Double(eh) / 2
        func e(_ x: Int, _ y: Int, _ ax: Double, _ ay: Double) -> Double {
            let dx = (Double(x) - cx) / ax, dy = (Double(y) - cy) / ay
            return dx * dx + dy * dy
        }
        var rows: [String] = []
        for y in 0..<eh {
            var r = ""
            for x in 0..<w {
                if e(x, y, rx, ry) > 1 { r += "." }
                else if e(x, y, rx - 1, ry - 1) > 1 { r += "K" }
                else if e(x, y, rx - 2.8, ry - 1) > 1 || y < 2 { r += "B" }
                else { r += Double(y) < Double(eh) * 0.62 ? "S" : "Q" }
            }
            rows.append(r)
        }
        let lw = max(4, w / 6), gap = max(2, w / 5)
        let lx = Int(cx - Double(gap) / 2) - lw + 1, rxl = Int(cx + Double(gap) / 2) + 1
        for y in 0..<legs {
            var r = Array(repeating: Character("."), count: w)
            for x0 in [lx, rxl] {
                for x in x0..<(x0 + lw) { r[x] = (y == legs - 1 || x == x0 || x == x0 + lw - 1) ? "K" : "B" }
            }
            rows.append(String(r))
        }
        return rows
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
