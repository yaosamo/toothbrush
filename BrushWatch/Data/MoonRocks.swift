import SwiftUI
import UIKit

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
    ] + newMoonRocks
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

/// Crisp orthographic 16×16×16 horizontal sprite-stack renderer for every museum piece.
/// The 20 Moon Rocks use hand-crafted 3D volumetric models; gems, treasures, fossils and shells are
/// automatically sculpted into 16×16×16 horizontal slices from their 12×12 pixel art.
enum MoonRockStack {
    static let size = 16
    static let bufferSize = 48

    private static var cache: [String: [UInt32]] = [:]
    private static var frameCache: [String: CGImage] = [:]
    private static let colorSpace = CGColorSpaceCreateDeviceRGB()

    static func hasStack(_ id: String) -> Bool { builders[id] != nil }

    private static func rgbHex(_ color: Color) -> UInt32 {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        let ri = UInt32(min(255, max(0, Int((r * 255).rounded()))))
        let gi = UInt32(min(255, max(0, Int((g * 255).rounded()))))
        let bi = UInt32(min(255, max(0, Int((b * 255).rounded()))))
        return (ri << 16) | (gi << 8) | bi
    }

    static func slices(for rock: MoonRock, blinking: Bool = false) -> [UInt32] {
        let key = blinking && !rock.blink.isEmpty ? "\(rock.id)#blink" : rock.id
        if let cached = cache[key] { return cached }
        let vol: [UInt32]
        if let fn = builders[rock.id] {
            vol = buildVolume(fn)
        } else {
            vol = sculptVolume(for: rock, blinking: blinking)
        }
        cache[key] = vol
        return vol
    }

    private static func buildVolume(_ fn: (Double, Double, Double) -> UInt32?) -> [UInt32] {
        var vol = [UInt32](repeating: 0, count: size * size * size)
        let half = Double(size - 1) / 2.0
        for y in 0..<size {
            let cy = Double(y) - half
            for z in 0..<size {
                let cz = Double(z) - half
                for x in 0..<size {
                    let cx = Double(x) - half
                    if let c = fn(cx, cy, cz) {
                        vol[(y * size + z) * size + x] = c
                    }
                }
            }
        }
        return vol
    }

    /// Sculpts any 12×12 pixel-art piece into a solid 16×16×16 horizontal slice stack using a smooth
    /// distance-to-edge thickness profile (faceted for gems, beveled for treasures, rounded for fossils/shells).
    private static func sculptVolume(for rock: MoonRock, blinking: Bool) -> [UInt32] {
        let rows = rock.rows.map { Array($0) }
        let h = rows.count, w = rows.first?.count ?? 0
        guard h > 0, w > 0 else { return [UInt32](repeating: 0, count: size * size * size) }

        var palette = rock.palette
        if blinking {
            for (k, v) in rock.blink { palette[k] = v }
        }
        var hexMap: [Character: UInt32] = [:]
        for (k, c) in palette { hexMap[k] = rgbHex(c) }

        // Smooth Euclidean distance transform from transparent / outer "K" outline
        var dist = Array(repeating: Array(repeating: 99.0, count: w), count: h)
        for r in 0..<h {
            for c in 0..<w {
                let ch = rows[r][c]
                if ch == "." || ch == "K" { dist[r][c] = 0 }
            }
        }
        let dirs: [(Int, Int, Double)] = [
            (1, 0, 1), (-1, 0, 1), (0, 1, 1), (0, -1, 1),
            (1, 1, 1.414), (-1, 1, 1.414), (1, -1, 1.414), (-1, -1, 1.414)
        ]
        for _ in 0..<8 {
            for r in 0..<h {
                for c in 0..<w where dist[r][c] > 0 {
                    var best = dist[r][c]
                    for (dr, dc, step) in dirs {
                        let nr = r + dr, nc = c + dc
                        let v = (nr < 0 || nr >= h || nc < 0 || nc >= w) ? 0.0 : dist[nr][nc]
                        if v + step < best { best = v + step }
                    }
                    dist[r][c] = best
                }
            }
        }
        let maxD = max(1.0, dist.flatMap { $0 }.max() ?? 1.0)
        let isGem = rock.isGem
        let isMetal = isGem || rock.isTreasure
        let maxHalfZ: Double = isGem ? 4.6 : rock.isTreasure ? 3.2 : 4.1

        var vol = [UInt32](repeating: 0, count: size * size * size)
        let halfZCenter = Double(size - 1) / 2.0
        let xPad = (size - w) / 2
        let yPad = (size - h) / 2

        for r in 0..<h {
            // Flip row so bottom of 2D sprite sits at low Y slice, top at high Y slice
            let y = yPad + (h - 1 - r)
            guard y >= 0, y < size else { continue }
            for c in 0..<w {
                let ch = rows[r][c]
                if ch == "." || ch == "K" { continue }
                let x = xPad + c
                guard x >= 0, x < size, let rgb = hexMap[ch] else { continue }

                let u = dist[r][c] / maxD
                let profile: Double
                if isGem {
                    profile = pow(u, 0.72)
                } else if rock.isTreasure {
                    profile = min(1.0, u * 1.9)
                } else {
                    profile = sqrt(max(0.0, 1.0 - (1.0 - u) * (1.0 - u)))
                }
                let hz = max(0.8, profile * maxHalfZ)
                let zMin = max(0, Int((halfZCenter - hz).rounded()))
                let zMax = min(size - 1, Int((halfZCenter + hz).rounded()))
                let packed = px(rgb, metal: isMetal)
                for z in zMin...zMax {
                    vol[(y * size + z) * size + x] = packed
                }
            }
        }
        return vol
    }

    /// Cached discrete turntable frame (24 angles) for lightweight 3D spinning on museum tables.
    static func cachedFrame(rock: MoonRock, step: Int, steps: Int = 24, blinking: Bool = false, showShadow: Bool = false) -> CGImage? {
        let s = ((step % steps) + steps) % steps
        let blinkKey = blinking && !rock.blink.isEmpty ? "1" : "0"
        let key = "\(rock.id)|\(s)|\(blinkKey)|\(showShadow ? 1 : 0)"
        if let hit = frameCache[key] { return hit }
        let angle = (Double(s) / Double(steps)) * .pi * 2
        guard let img = render(rock: rock, angle: angle, bob: 0, blinking: blinking, showShadow: showShadow) else { return nil }
        frameCache[key] = img
        return img
    }

    /// Renders one 48×48 pixel-art frame of the sprite stack at `angle` (radians).
    static func render(rock: MoonRock, angle: Double, bob: Double = 0, blinking: Bool = false, squashY: Double = 0.68, showShadow: Bool = true) -> CGImage? {
        let vol = slices(for: rock, blinking: blinking)
        let buf = bufferSize
        var data = [UInt8](repeating: 0, count: buf * buf * 4)

        let ca = cos(angle), sa = sin(angle)
        let cxBuf = Double(buf) / 2.0
        let cyBuf = Double(buf) / 2.0 + 7.0
        let halfS = Double(size - 1) / 2.0

        // Soft pixel ground shadow
        if showShadow {
            for py in 0..<buf {
                let dy = (Double(py) - (cyBuf + 4.0)) / (9.5 * squashY)
                if abs(dy) > 1.0 { continue }
                for px in 0..<buf {
                    let dx = (Double(px) - cxBuf) / 9.5
                    if dx * dx + dy * dy <= 1.0 {
                        let off = (py * buf + px) * 4
                        data[off] = 18; data[off + 1] = 10; data[off + 2] = 32; data[off + 3] = 95
                    }
                }
            }
        }

        // Stack horizontal slices bottom (0) -> top (15) via inverse rotation (zero gaps)
        let sweepPos = sin(angle * 1.6) * 5.5
        for i in 0..<size {
            let layerY = cyBuf - Double(i) + bob
            let light = 0.72 + 0.34 * (Double(i) / Double(size - 1))
            let sliceBase = i * size * size

            let minY = max(1, Int(floor(layerY - 12.0)))
            let maxY = min(buf - 2, Int(ceil(layerY + 12.0)))
            let minX = max(1, Int(floor(cxBuf - 12.0)))
            let maxX = min(buf - 2, Int(ceil(cxBuf + 12.0)))

            for py in minY...maxY {
                let dy = (Double(py) - layerY) / squashY
                for px in minX...maxX {
                    let dx = Double(px) - cxBuf
                    let sx = Int((dx * ca + dy * sa + halfS).rounded())
                    let sz = Int((-dx * sa + dy * ca + halfS).rounded())
                    if sx < 0 || sx >= size || sz < 0 || sz >= size { continue }
                    let packed = vol[sliceBase + sz * size + sx]
                    if packed == 0 { continue }

                    let isMetal = (packed & 0x01000000) != 0
                    let r0 = Double((packed >> 16) & 0xFF)
                    let g0 = Double((packed >> 8) & 0xFF)
                    let b0 = Double(packed & 0xFF)

                    let front = dy > 0 ? 1.04 : 0.94
                    var factor = light * front
                    var spec = 0.0
                    if isMetal {
                        let dist = abs((dx * 0.85 - Double(i - 7) * 0.5) - sweepPos)
                        if dist < 1.6 {
                            spec = (1.0 - dist / 1.6) * 0.42
                        }
                        factor *= (dy > 0 ? 1.05 : 0.86)
                    }

                    let off = (py * buf + px) * 4
                    data[off]     = UInt8(min(255, max(0, Int((r0 * factor + spec * 255).rounded()))))
                    data[off + 1] = UInt8(min(255, max(0, Int((g0 * factor + spec * 255).rounded()))))
                    data[off + 2] = UInt8(min(255, max(0, Int((b0 * factor + spec * 255).rounded()))))
                    data[off + 3] = 255
                }
            }
        }

        // Crisp 1px dark silhouette outline around solid pixels
        var solid = [Bool](repeating: false, count: buf * buf)
        for p in 0..<(buf * buf) where data[p * 4 + 3] == 255 { solid[p] = true }
        for y in 1..<(buf - 1) {
            for x in 1..<(buf - 1) {
                let idx = y * buf + x
                if solid[idx] { continue }
                if solid[idx - 1] || solid[idx + 1] || solid[idx - buf] || solid[idx + buf] {
                    let off = idx * 4
                    data[off] = 27; data[off + 1] = 27; data[off + 2] = 42; data[off + 3] = 255
                }
            }
        }

        let cfData = Data(data) as CFData
        guard let provider = CGDataProvider(data: cfData) else { return nil }
        return CGImage(
            width: buf, height: buf,
            bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: buf * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
        )
    }

    // MARK: - 20 Volumetric 16×16×16 Moon Rock Recipes

    private static func px(_ hex: UInt32, metal: Bool = false) -> UInt32 {
        hex | (metal ? 0x01000000 : 0x02000000)
    }
    private static func h3(_ x: Double, _ y: Double, _ z: Double) -> Double { sqrt(x * x + y * y + z * z) }
    private static func h2(_ x: Double, _ y: Double) -> Double { sqrt(x * x + y * y) }

    private static let builders: [String: (Double, Double, Double) -> UInt32?] = [
        // Original 8
        "moon_pebble": { x, y, z in
            let r = h3(x * 0.96, y * 1.08, z * 0.96)
            if r > 5.9 { return nil }
            let craters: [(Double, Double, Double, Double)] = [
                (2.6, 1.8, 3.6, 1.6), (-2.8, -1.2, 3.4, 1.5), (3.4, -0.8, -2.5, 1.5),
                (-2.5, 2.0, -3.0, 1.6), (0.2, 4.2, -1.0, 1.4), (0.0, -1.0, -4.5, 1.6)
            ]
            for (cx, cy, cz, cr) in craters {
                let d = h3(x - cx, y - cy, z - cz)
                if d < cr { return nil }
                if d < cr + 0.7 { return px(0x6A6A78) }
            }
            return px(y > 2.0 ? 0xD8D8E4 : y > -1.8 ? 0xB4B4C2 : 0x8E8E9C)
        },
        "crater_crystal": { x, y, z in
            let baseR = h2(x, z)
            if y <= -2.8 && y >= -6.6 && baseR <= 6.2 - (y + 4.8) * 0.35 {
                return px(y > -3.8 ? 0xA2A2B2 : 0x6E6E7E)
            }
            let spires: [(Double, Double, Double, Double, UInt32, UInt32)] = [
                (0, 0, 7.0, 2.1, 0x6EAAFA, 0xD8F0FF),
                (-3.0, 1.8, 3.8, 1.5, 0x3C7FD8, 0xBFE2FF),
                (2.9, 1.9, 4.5, 1.5, 0x6EAAFA, 0xFFFFFF),
                (1.9, -2.9, 3.3, 1.4, 0x3C7FD8, 0x6EAAFA),
                (-2.4, -2.5, 2.5, 1.35, 0x3C7FD8, 0xBFE2FF)
            ]
            for (sx, sz, topY, rad, col, tip) in spires {
                if y < -3.0 || y > topY { continue }
                let t = (y + 3.0) / (topY + 3.0)
                let w = rad * (1.0 - t * 0.72)
                if abs(x - sx) + abs(z - sz) <= w * 1.35 {
                    return px(t > 0.72 ? tip : col, metal: true)
                }
            }
            return nil
        },
        "starlight_opal": { x, y, z in
            let r = h3(x, y * 1.05, z)
            if r > 5.8 { return nil }
            let w = sin(x * 0.9 + y * 0.7) + cos(z * 0.9 - y * 0.8)
            if w > 1.15 { return px(0xFFFFFF, metal: true) }
            if w > 0.35 { return px(0xB8F0FF, metal: true) }
            if w > -0.45 { return px(0xFFB8E6, metal: true) }
            return px(0xC8B8FF, metal: true)
        },
        "lunar_geode": { x, y, z in
            let r = h3(x, y, z)
            if r > 6.4 { return nil }
            let innerR = h3(x, y, z - 1.2)
            if z > 1.8 {
                if r > 4.9 && z < 2.8 { return px(0x9898A8) }
                if h2(x - 1.6, y - 0.8) < 1.1 && z < 4.4 { return px(0xE4CCFF, metal: true) }
                if h2(x + 1.8, y + 1.2) < 1.1 && z < 4.0 { return px(0xFFFFFF, metal: true) }
                if h2(x + 0.2, y - 2.0) < 1.0 && z < 3.6 { return px(0xA868F8, metal: true) }
                return nil
            }
            if innerR < 4.6 && z > -1.8 {
                if innerR > 3.2 {
                    let odd = (Int((x + y + z).rounded()) & 1) == 0
                    return px(odd ? 0x9B5CF0 : 0xD8B8FF, metal: true)
                }
                return nil
            }
            if r > 4.9 { return px(sin(x * 1.4 + y * 1.8 + z) > 0.2 ? 0x9494A4 : 0x686878) }
            return px(0x7844C8)
        },
        "moon_pearl": { x, y, z in
            let r = h3(x, y, z)
            if r > 4.9 { return nil }
            if r > 3.8 && y > 1.5 && x < 1.0 { return px(0xFFFFFF, metal: true) }
            return px(y > 0.8 ? 0xF4F0FA : y > -1.8 ? 0xDDD8EC : 0xB8B2CC, metal: true)
        },
        "glow_moonstone": { x, y, z in
            let ey = (y + 0.4) / 6.0
            if ey < -1.0 || ey > 1.0 { return nil }
            let taper = max(0.15, 1.0 - ey * 0.55)
            let er = h2(x, z) / (4.4 * taper)
            if er * er + ey * ey > 1.0 { return nil }
            if ey > 0.25 && er < 0.55 { return px(0xFFFFFF, metal: true) }
            return px(ey > -0.15 ? 0xA8FFF0 : ey > -0.55 ? 0x5FD8C8 : 0x2E9A90, metal: true)
        },
        "comet_shard": { x, y, z in
            // Icy head around (+1.5, +1.5, 0) + fiery tail toward (-4, -4, 0)
            let head = h3(x - 1.5, y - 1.5, z)
            if head <= 3.6 {
                return px(head < 2.1 ? 0xFFFFFF : head < 3.0 ? 0xBFE2FF : 0x6EAAFA, metal: true)
            }
            // Diagonal comet tail
            let t = (-x - y) / 8.0
            if t >= 0.0 && t <= 1.25 {
                let perp = h2(x - y, z * 1.3)
                if perp <= (1.25 - t) * 2.7 {
                    return px(t > 0.65 ? 0xFF8A3D : t > 0.35 ? 0xFFE25A : 0x6EAAFA, metal: true)
                }
            }
            return nil
        },
        "rainbow_meteorite": { x, y, z in
            let r = h3(x * 0.98, y * 1.04, z * 0.98)
            if r > 5.8 { return nil }
            if h3(x - 2.8, y - 1.2, z - 3.2) < 1.5 { return nil }
            if h3(x + 2.6, y + 1.5, z + 3.0) < 1.4 { return nil }
            let bands: [UInt32] = [0x9B5CF0, 0x3C7FD8, 0x5CC870, 0xFFE25A, 0xFF8A3D, 0xE84A5A]
            let idx = min(bands.count - 1, max(0, Int(((y + 5.5) / 11.0) * Double(bands.count))))
            return px(bands[idx], metal: true)
        },
        // New 12
        "lunar_cheese_rock": { x, y, z in
            let r = h3(x * 0.96, y * 1.04, z * 0.96)
            if r > 6.1 { return nil }
            let craters: [(Double, Double, Double, Double)] = [
                (3.1, 2.0, 3.8, 1.85), (-2.9, -1.6, 3.9, 1.75), (0.3, -3.2, 3.5, 1.55),
                (4.0, -1.0, -2.8, 1.8), (-3.4, 2.3, -3.1, 1.9), (0.5, 4.4, -1.6, 1.7),
                (0.0, 0.2, -4.8, 1.9)
            ]
            for (cx, cy, cz, cr) in craters {
                let d = h3(x - cx, y - cy, z - cz)
                if d < cr { return nil }
                if d < cr + 0.8 { return px(0xC88A1A) }
            }
            return px(y > 2.2 ? 0xFFF08A : y > -1.8 ? 0xF4C838 : 0xC88A1A)
        },
        "eclipse_stone": { x, y, z in
            let r = h3(x, y, z)
            if r <= 4.1 { return px(r > 3.2 && y > 0.5 ? 0x363058 : 0x201C36, metal: true) }
            let rXY = h2(x, y)
            if abs(z) < 0.9 && rXY >= 5.0 && rXY <= 6.7 { return px(rXY > 5.9 ? 0xFFE25A : 0xFF8A3D, metal: true) }
            let rYZ = h2(y, z)
            if abs(x) < 0.85 && rYZ >= 5.2 && rYZ <= 6.5 { return px(0xFFE25A, metal: true) }
            return nil
        },
        "nebula_orb": { x, y, z in
            let r = h3(x, y, z)
            if r > 5.8 { return nil }
            let swirl = sin(atan2(z, x) * 2.0 + y * 0.55)
            let star = sin(x * 3.1) * cos(y * 2.7) * sin(z * 3.3)
            if star > 0.68 { return px(0xFFFFFF, metal: true) }
            if swirl > 0.35 { return px(0x5CE8FF, metal: true) }
            if swirl > -0.25 { return px(0xFF6BC8, metal: true) }
            return px(r > 4.2 ? 0x8A3CE8 : 0x3A1C6E, metal: true)
        },
        "saturn_pebble": { x, y, z in
            let r = h3(x, y, z)
            let a = 0.35
            let rx = x * cos(a) + y * sin(a)
            let ry = -x * sin(a) + y * cos(a)
            let ringR = h2(rx, z)
            if abs(ry) < 0.72 && ringR >= 5.2 && ringR <= 7.6 {
                return px(ringR > 6.6 ? 0xFFF0A8 : ringR > 5.8 ? 0xF2C85B : 0xC89238, metal: true)
            }
            if r <= 4.3 {
                if h3(x - 2.2, y - 1.4, z - 2.6) < 1.35 { return nil }
                if h3(x + 2.5, y + 1.0, z + 2.2) < 1.25 { return nil }
                return px(y > 1.2 ? 0xEDA87E : y > -1.3 ? 0xC87A52 : 0x8C5036)
            }
            return nil
        },
        "alien_egg_rock": { x, y, z in
            let nr = h2(x, z)
            if y <= -1.6 && y >= -6.2 {
                if nr <= 6.3 && nr >= (y > -4.0 ? 3.5 : 0) {
                    return px(y > -3.0 ? 0x8A889E : 0x585668)
                }
            }
            let ey = (y - 0.5) / 5.6
            if ey >= -1.0 && ey <= 1.0 {
                let taper = 1.0 - ey * 0.24
                let er = h2(x, z) / (4.0 * taper)
                if er * er + ey * ey <= 1.0 {
                    let spot = sin(x * 1.45) * cos(y * 1.3) * sin(z * 1.45)
                    if spot > 0.3 { return px(0xC4FF94, metal: true) }
                    if spot < -0.35 { return px(0x2E7838) }
                    return px(0x5CD85A)
                }
            }
            return nil
        },
        "meteor_iron": { x, y, z in
            let r = h3(x * 1.02, y * 0.94, z * 1.08)
            let bump = sin(x * 1.0 + z * 0.9) * 0.55 + cos(y * 1.2 - x * 0.8) * 0.45
            if r + bump > 5.9 { return nil }
            if x > 2.2 && y < 1.0 && z > 0.5 && r + bump > 4.2 {
                return px(y < -0.8 ? 0xFFE05A : 0xFF7A2E, metal: true)
            }
            if h3(x + 2.4, y - 1.9, z - 2.6) < 1.6 { return nil }
            if h3(x - 1.6, y + 2.5, z + 2.7) < 1.5 { return nil }
            return px(y > 1.2 ? 0xB8C0D0 : 0x788096, metal: true)
        },
        "solar_flare_shard": { x, y, z in
            let oct = abs(x) * 1.25 + abs(y) * 0.85 + abs(z) * 1.25
            if oct <= 5.9 {
                if oct < 2.6 { return px(0xFFFFFF, metal: true) }
                if oct < 4.0 { return px(0xFFE24A, metal: true) }
                if oct < 5.0 { return px(0xFF7A24, metal: true) }
                return px(0xD82E2E, metal: true)
            }
            if abs(y) < 3.0 {
                if abs(z) < 0.85 && abs(x) < 6.3 - abs(y) * 0.9 { return px(0xFF7A24, metal: true) }
                if abs(x) < 0.85 && abs(z) < 6.3 - abs(y) * 0.9 { return px(0xFFE24A, metal: true) }
            }
            return nil
        },
        "void_basalt": { x, y, z in
            // Clustered hexagonal basalt columns at staggered heights
            let cols: [(Double, Double, Double, Double)] = [
                (0.0, 0.0, 6.2, 2.3), (-3.1, 1.4, 3.6, 2.0), (3.0, 1.2, 4.4, 2.0),
                (1.6, -2.8, 2.4, 1.9), (-2.2, -2.5, 1.4, 1.9), (0.2, 3.2, 2.8, 1.8)
            ]
            for (cx, cz, topY, rad) in cols {
                if y < -6.2 || y > topY { continue }
                let dx = abs(x - cx), dz = abs(z - cz)
                if max(dx, dz * 0.866 + dx * 0.5) <= rad {
                    if y > topY - 1.1 { return px(0xB8C0D8, metal: true) }
                    return px(y > topY - 2.6 ? 0x868CA8 : dx + dz > rad * 1.1 ? 0x2E3042 : 0x4E526A, metal: true)
                }
            }
            return nil
        },
        "stardust_cluster": { x, y, z in
            let br = h2(x, z)
            if y <= -2.0 && y >= -6.2 && br <= 6.2 {
                return px(y > -3.4 ? 0x423C74 : 0x262248, metal: true)
            }
            let sy = y - 1.6
            let star = abs(x) + abs(sy) + abs(z)
            let armX = abs(z) < 1.1 && abs(x) < 5.0 - abs(sy) * 0.7 && abs(sy) < 4.2
            let armZ = abs(x) < 1.1 && abs(z) < 5.0 - abs(sy) * 0.7 && abs(sy) < 4.2
            if star <= 4.7 || armX || armZ {
                if star < 2.1 { return px(0xFFFFFF, metal: true) }
                return px(sy > 0 ? 0xFFF6A8 : 0xFFD83A, metal: true)
            }
            return nil
        },
        "frozen_comet_ice": { x, y, z in
            let r = h3(x, y * 0.9, z)
            let facet = abs(x) * 0.9 + abs(y) * 0.75 + abs(z) * 0.9
            if facet <= 6.2 && r <= 6.0 {
                if y > 2.6 || facet < 2.8 { return px(0xFFFFFF, metal: true) }
                if y > 0.0 { return px(0xC8F2FF, metal: true) }
                return px(y > -2.5 ? 0x7CD0FA : 0x3C8EC8, metal: true)
            }
            return nil
        },
        "plasma_core": { x, y, z in
            let r = h3(x, y, z)
            if r > 5.8 { return nil }
            // Glowing electric cyan & pink energy veins wrapping around all sides
            let v1 = abs(sin(x * 0.75 + y * 0.65) + cos(z * 0.85))
            let v2 = abs(cos(x * 0.8 - z * 0.7) + sin(y * 0.85))
            if v1 < 0.28 { return px(0x4AF0FF, metal: true) }
            if v2 < 0.25 { return px(0xFF62D8, metal: true) }
            if v1 < 0.42 && v2 < 0.42 { return px(0xFFFFFF, metal: true) }
            return px(y > 0.5 ? 0x4E4068 : 0x2E2440)
        },
        "galaxy_fossil": { x, y, z in
            let r = h2(x, z)
            if h3(x, y * 1.1, z) < 2.6 { return px(0xFFFFFF, metal: true) }
            if h3(x, y * 1.4, z) < 3.6 { return px(0xFFE66A, metal: true) }
            if abs(y) <= 1.2 && r >= 2.2 && r <= 7.2 {
                let ang = atan2(z, x)
                if sin(ang * 2.0 - r * 0.88) > 0.12 {
                    if r < 4.5 { return px(0xF062D0, metal: true) }
                    if r < 6.0 { return px(0x5CE0FF, metal: true) }
                    return px(0x624AC8, metal: true)
                }
            }
            return nil
        }
    ]
}

/// Interactive 3D sprite-stacked view of any museum piece (moon rock, gem, treasure, fossil or shell).
struct MoonRockStackView: View {
    let rock: MoonRock
    var size: CGFloat = 190
    var angle: Double
    var bob: Double = 0
    var blinking = false
    var sparkle = true

    var body: some View {
        ZStack {
            if let img = MoonRockStack.render(rock: rock, angle: angle, bob: bob, blinking: blinking) {
                Image(decorative: img, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: size, height: size)
            } else {
                MoonRockView(rock: rock, size: size, sparkle: false)
            }
        }
        .overlay(alignment: .topTrailing) {
            if sparkle, rock.rarity >= .epic {
                TimelineView(.periodic(from: .now, by: 0.45)) { ctx in
                    let on = Int(ctx.date.timeIntervalSinceReferenceDate / 0.45) % 3 != 0
                    PixelIconView(icon: .sparkle, size: size * 0.24)
                        .opacity(on ? 1 : 0.2)
                        .offset(x: -size * 0.06, y: size * 0.04)
                }
            }
        }
    }
}

/// Lightweight cached 3D spinning piece for museum display tables.
struct SpinningMuseumPiece: View {
    let rock: MoonRock
    var size: CGFloat = 46

    private var phase: Int {
        var h = 0
        for b in rock.id.utf8 { h = (h &* 31 &+ Int(b)) & 0xFFFF }
        return h % 24
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 10)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            let step = (Int(t * 7.5) + phase) % 24
            let blinking = !rock.blink.isEmpty && Int(t / 0.45) % 2 == 1
            ZStack {
                if let img = MoonRockStack.cachedFrame(rock: rock, step: step, steps: 24, blinking: blinking, showShadow: false) {
                    Image(decorative: img, scale: 1)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: size, height: size)
                } else {
                    MoonRockView(rock: rock, size: 30, sparkle: false)
                }
            }
            .overlay(alignment: .topTrailing) {
                if rock.rarity >= .epic {
                    let on = Int(t / 0.45) % 3 != 0
                    PixelIconView(icon: .sparkle, size: 11)
                        .opacity(on ? 1 : 0.2)
                        .offset(x: -5, y: 6)
                }
            }
        }
    }
}
