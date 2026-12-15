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

/// Crisp orthographic 20×20×20 horizontal sprite-stack renderer for every museum piece.
/// Uses tight 44×44 framing, precomputed 3D surface normals, cavity AO, 3-band cel shading,
/// metallic sheen, 2× sub-slices, and a 1px dark silhouette outline.
enum MoonRockStack {
    static let size = 20
    static let bufferSize = 44

    struct Volume {
        let cells: [UInt32]
        let nx: [Float]
        let ny: [Float]
        let nz: [Float]
        let ao: [Float]
    }

    private static let lock = NSLock()
    private static var cache: [String: Volume] = [:]
    private static var meshCache: [String: [VoxelFace]] = [:]
    private static var frameCache: [String: CGImage] = [:]
    private static let colorSpace = CGColorSpaceCreateDeviceRGB()

    /// One exposed face of a 2× EPX rounded 24×24 3D voxel mesh (used for treasures, gems, fossils, shells).
    private struct VoxelFace {
        let cx: Float, cy: Float, cz: Float
        let nx: Float, ny: Float, nz: Float
        let v0: (Float, Float, Float)
        let v1: (Float, Float, Float)
        let v2: (Float, Float, Float)
        let v3: (Float, Float, Float)
        let r: Float, g: Float, b: Float
        let isK: Bool
        let isFrontBack: Bool
    }

    // Normalized key light (upper-left-front)
    private static let lx: Float = -0.449
    private static let ly: Float =  0.619
    private static let lz: Float =  0.639

    static func hasStack(_ id: String) -> Bool { builders[id] != nil }

    private static func rgbHex(_ color: Color) -> UInt32 {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        let ri = UInt32(min(255, max(0, Int((r * 255).rounded()))))
        let gi = UInt32(min(255, max(0, Int((g * 255).rounded()))))
        let bi = UInt32(min(255, max(0, Int((b * 255).rounded()))))
        return (ri << 16) | (gi << 8) | bi
    }

    static func volume(for rock: MoonRock, blinking: Bool = false) -> Volume {
        let key = blinking && !rock.blink.isEmpty ? "\(rock.id)#blink" : rock.id
        lock.lock()
        if let cached = cache[key] { lock.unlock(); return cached }
        lock.unlock()
        let cells = builders[rock.id].map(buildCells) ?? sculptCells(for: rock, blinking: blinking)
        let vol = computeLighting(cells)
        lock.lock()
        cache[key] = vol
        lock.unlock()
        return vol
    }

    private static func buildCells(_ fn: (Double, Double, Double) -> UInt32?) -> [UInt32] {
        var cells = [UInt32](repeating: 0, count: size * size * size)
        let half = Double(size - 1) / 2.0
        let scaleTo16 = 16.0 / Double(size)
        for y in 0..<size {
            let cy = (Double(y) - half) * scaleTo16
            for z in 0..<size {
                let cz = (Double(z) - half) * scaleTo16
                for x in 0..<size {
                    let cx = (Double(x) - half) * scaleTo16
                    if let c = fn(cx, cy, cz) {
                        cells[(y * size + z) * size + x] = c
                    }
                }
            }
        }
        return cells
    }

    /// Precomputes smooth 3D surface normals (3×3×3 occupancy gradient) and cavity AO.
    private static func computeLighting(_ cells: [UInt32]) -> Volume {
        let total = size * size * size
        var nx = [Float](repeating: 0, count: total)
        var ny = [Float](repeating: 0, count: total)
        var nz = [Float](repeating: 0, count: total)
        var ao = [Float](repeating: 1, count: total)

        for y in 0..<size {
            for z in 0..<size {
                for x in 0..<size {
                    let idx = (y * size + z) * size + x
                    if cells[idx] == 0 { continue }
                    var gx: Float = 0, gy: Float = 0, gz: Float = 0
                    var neighbors = 0
                    for dy in -1...1 {
                        let ny0 = y + dy
                        if ny0 < 0 || ny0 >= size { continue }
                        for dz in -1...1 {
                            let nz0 = z + dz
                            if nz0 < 0 || nz0 >= size { continue }
                            let rowBase = (ny0 * size + nz0) * size
                            for dx in -1...1 {
                                if dx == 0 && dy == 0 && dz == 0 { continue }
                                let nx0 = x + dx
                                if nx0 < 0 || nx0 >= size { continue }
                                if cells[rowBase + nx0] != 0 {
                                    gx -= Float(dx); gy -= Float(dy); gz -= Float(dz)
                                    neighbors += 1
                                }
                            }
                        }
                    }
                    let len = sqrt(gx * gx + gy * gy + gz * gz)
                    if len > 0.001 {
                        nx[idx] = gx / len; ny[idx] = gy / len; nz[idx] = gz / len
                    } else {
                        ny[idx] = 1
                    }
                    ao[idx] = 1.0 - Float(max(0, neighbors - 11)) / 15.0 * 0.35
                }
            }
        }
        return Volume(cells: cells, nx: nx, ny: ny, nz: nz, ao: ao)
    }

    /// Sculpts any 12×12 pixel-art piece into a bold 20×20×20 horizontal slice stack using a smooth
    /// distance-to-edge thickness profile (faceted for gems, beveled for treasures, rounded for fossils/shells).
    private static func sculptCells(for rock: MoonRock, blinking: Bool) -> [UInt32] {
        let rows = rock.rows.map { Array($0) }
        let h = rows.count, w = rows.first?.count ?? 0
        guard h > 0, w > 0 else { return [UInt32](repeating: 0, count: size * size * size) }

        var palette = rock.palette
        if blinking {
            for (k, v) in rock.blink { palette[k] = v }
        }
        var hexMap: [Character: UInt32] = [:]
        for (k, c) in palette { hexMap[k] = rgbHex(c) }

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
        let maxHalfZ: Double = isGem ? 5.6 : rock.isTreasure ? 3.8 : 5.0

        // Scale the 12×12 art cleanly into an 18×18 region inside the 20×20×20 volume
        var cells = [UInt32](repeating: 0, count: size * size * size)
        let halfZCenter = Double(size - 1) / 2.0
        for y in 1..<(size - 1) {
            let srcR = h - 1 - Int((Double(y - 1) / Double(size - 2)) * Double(h))
            let r = min(h - 1, max(0, srcR))
            for x in 1..<(size - 1) {
                let c = min(w - 1, max(0, Int((Double(x - 1) / Double(size - 2)) * Double(w))))
                let ch = rows[r][c]
                if ch == "." || ch == "K" { continue }
                guard let rgb = hexMap[ch] else { continue }

                let u = dist[r][c] / maxD
                let profile: Double
                if isGem {
                    profile = pow(u, 0.72)
                } else if rock.isTreasure {
                    profile = min(1.0, u * 1.9)
                } else {
                    profile = sqrt(max(0.0, 1.0 - (1.0 - u) * (1.0 - u)))
                }
                let hz = max(1.0, profile * maxHalfZ)
                let zMin = max(0, Int((halfZCenter - hz).rounded()))
                let zMax = min(size - 1, Int((halfZCenter + hz).rounded()))
                let packed = px(rgb, metal: isMetal)
                for z in zMin...zMax {
                    cells[(y * size + z) * size + x] = packed
                }
            }
        }
        return cells
    }

    /// Non-blocking cache lookup for a discrete turntable frame.
    static func peekCachedFrame(rock: MoonRock, step: Int, steps: Int = 24, blinking: Bool = false, showShadow: Bool = false) -> CGImage? {
        let s = ((step % steps) + steps) % steps
        let blinkKey = blinking && !rock.blink.isEmpty ? "1" : "0"
        let key = "\(rock.id)|\(s)|\(blinkKey)|\(showShadow ? 1 : 0)"
        lock.lock()
        let hit = frameCache[key]
        lock.unlock()
        return hit
    }

    /// Cached discrete turntable frame (24 angles) for lightweight 3D spinning on museum tables.
    static func cachedFrame(rock: MoonRock, step: Int, steps: Int = 24, blinking: Bool = false, showShadow: Bool = false) -> CGImage? {
        let s = ((step % steps) + steps) % steps
        let blinkKey = blinking && !rock.blink.isEmpty ? "1" : "0"
        let key = "\(rock.id)|\(s)|\(blinkKey)|\(showShadow ? 1 : 0)"
        lock.lock()
        if let hit = frameCache[key] { lock.unlock(); return hit }
        lock.unlock()
        let angle = (Double(s) / Double(steps)) * .pi * 2
        guard let img = render(rock: rock, angle: angle, bob: 0, blinking: blinking, showShadow: showShadow) else { return nil }
        lock.lock()
        frameCache[key] = img
        lock.unlock()
        return img
    }

    /// Builds and caches the exposed faces of a 2× EPX corner-rounded 24×24 3D voxel mesh for any 12×12 museum piece.
    private static func epxMesh(for rock: MoonRock, blinking: Bool) -> [VoxelFace] {
        let key = blinking && !rock.blink.isEmpty ? "\(rock.id)#blink" : rock.id
        lock.lock()
        if let hit = meshCache[key] { lock.unlock(); return hit }
        lock.unlock()

        let base = rock.rows.map { Array($0) }
        let bh = base.count, bw = base.first?.count ?? 0
        guard bh > 0, bw > 0 else { return [] }

        // 1. EPX 2× corner-rounding upscale (12×12 -> 24×24)
        let h = bh * 2, w = bw * 2
        var grid = Array(repeating: Array(repeating: Character("."), count: w), count: h)
        func at(_ r: Int, _ c: Int) -> Character { (r < 0 || r >= bh || c < 0 || c >= bw) ? "." : base[r][c] }
        for r in 0..<bh {
            for c in 0..<bw {
                let p = at(r, c), a = at(r - 1, c), b = at(r, c + 1), l = at(r, c - 1), d = at(r + 1, c)
                var p1 = p, p2 = p, p3 = p, p4 = p
                if l == a && l != d && a != b { p1 = a }
                if a == b && a != l && b != d { p2 = b }
                if d == l && d != b && l != a { p3 = l }
                if b == d && b != a && d != l { p4 = d }
                grid[r * 2][c * 2] = p1
                grid[r * 2][c * 2 + 1] = p2
                grid[r * 2 + 1][c * 2] = p3
                grid[r * 2 + 1][c * 2 + 1] = p4
            }
        }

        // 2. Euclidean distance transform from transparent / outer "K" outline
        var dist = Array(repeating: Array(repeating: 99.0, count: w), count: h)
        for r in 0..<h {
            for c in 0..<w where grid[r][c] == "." || grid[r][c] == "K" { dist[r][c] = 0 }
        }
        let dirs: [(Int, Int, Double)] = [
            (1, 0, 1), (-1, 0, 1), (0, 1, 1), (0, -1, 1),
            (1, 1, 1.414), (-1, 1, 1.414), (1, -1, 1.414), (-1, -1, 1.414)
        ]
        for _ in 0..<10 {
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

        var palette = rock.palette
        if blinking { for (k, v) in rock.blink { palette[k] = v } }
        var rgbMap: [Character: (Float, Float, Float)] = ["K": (27, 27, 42)]
        for (k, col) in palette {
            let hx = rgbHex(col)
            rgbMap[k] = (Float((hx >> 16) & 0xFF), Float((hx >> 8) & 0xFF), Float(hx & 0xFF))
        }

        // 3. Build 3D occupancy grid (24 × 24 × 13)
        let zHalfMax = 6
        let zCount = zHalfMax * 2 + 1
        var occ = [Bool](repeating: false, count: h * w * zCount)
        var voxColor = [(Float, Float, Float, Bool)](repeating: (0, 0, 0, false), count: h * w * zCount)
        let isGem = rock.isGem
        let depthScale: Double = isGem ? 4.4 : rock.isTreasure ? 3.2 : 3.8

        for r in 0..<h {
            for c in 0..<w {
                let ch = grid[r][c]
                if ch == "." { continue }
                let isK = ch == "K"
                guard let rgb = rgbMap[ch] else { continue }
                let u = dist[r][c] / maxD
                let prof = isGem ? pow(u, 0.72) : sqrt(max(0.0, 1.0 - (1.0 - u) * (1.0 - u)))
                let hz = isK ? 1 : min(zHalfMax, max(1, Int((prof * depthScale).rounded())))
                for z in -hz...hz {
                    let zi = z + zHalfMax
                    let idx = (r * w + c) * zCount + zi
                    occ[idx] = true
                    voxColor[idx] = (rgb.0, rgb.1, rgb.2, isK)
                }
            }
        }

        // 4. Extract exposed faces only
        let faceDefs: [(n: (Float, Float, Float), d: (Int, Int, Int), v: [(Float, Float, Float)])] = [
            ((0, 0, 1),  (0, 0, 1),  [(-0.5,-0.5,0.5),(0.5,-0.5,0.5),(0.5,0.5,0.5),(-0.5,0.5,0.5)]),
            ((0, 0,-1),  (0, 0,-1),  [(0.5,-0.5,-0.5),(-0.5,-0.5,-0.5),(-0.5,0.5,-0.5),(0.5,0.5,-0.5)]),
            ((1, 0, 0),  (1, 0, 0),  [(0.5,-0.5,0.5),(0.5,-0.5,-0.5),(0.5,0.5,-0.5),(0.5,0.5,0.5)]),
            ((-1, 0, 0), (-1, 0, 0), [(-0.5,-0.5,-0.5),(-0.5,-0.5,0.5),(-0.5,0.5,0.5),(-0.5,0.5,-0.5)]),
            ((0, 1, 0),  (0,-1, 0),  [(-0.5,0.5,0.5),(0.5,0.5,0.5),(0.5,0.5,-0.5),(-0.5,0.5,-0.5)]),
            ((0,-1, 0),  (0, 1, 0),  [(-0.5,-0.5,-0.5),(0.5,-0.5,-0.5),(0.5,-0.5,0.5),(-0.5,-0.5,0.5)]),
        ]
        var faces: [VoxelFace] = []
        let halfXY = Float(w - 1) / 2.0
        for r in 0..<h {
            for c in 0..<w {
                for zi in 0..<zCount {
                    let idx = (r * w + c) * zCount + zi
                    if !occ[idx] { continue }
                    let (cr, cg, cb, isK) = voxColor[idx]
                    let vx = Float(c) - halfXY
                    let vy = halfXY - Float(r)
                    let vz = Float(zi - zHalfMax)
                    for fd in faceDefs {
                        let nc = c + fd.d.0, nr = r + fd.d.1, nzi = zi + fd.d.2
                        if nc >= 0 && nc < w && nr >= 0 && nr < h && nzi >= 0 && nzi < zCount {
                            if occ[(nr * w + nc) * zCount + nzi] { continue }
                        }
                        faces.append(VoxelFace(
                            cx: vx, cy: vy, cz: vz,
                            nx: fd.n.0, ny: fd.n.1, nz: fd.n.2,
                            v0: (vx + fd.v[0].0, vy + fd.v[0].1, vz + fd.v[0].2),
                            v1: (vx + fd.v[1].0, vy + fd.v[1].1, vz + fd.v[1].2),
                            v2: (vx + fd.v[2].0, vy + fd.v[2].1, vz + fd.v[2].2),
                            v3: (vx + fd.v[3].0, vy + fd.v[3].1, vz + fd.v[3].2),
                            r: cr, g: cg, b: cb, isK: isK,
                            isFrontBack: abs(fd.n.2) > 0.5
                        ))
                    }
                }
            }
        }
        lock.lock()
        meshCache[key] = faces
        lock.unlock()
        return faces
    }

    /// Renders the 2× EPX rounded 24×24 3D voxel mesh into a crisp CGImage.
    private static func renderEPXVoxels(rock: MoonRock, yaw: Double, bob: Double, blinking: Bool, pixelSize: Int) -> CGImage? {
        let faces = epxMesh(for: rock, blinking: blinking)
        guard !faces.isEmpty else { return nil }
        guard let ctx = CGContext(
            data: nil, width: pixelSize, height: pixelSize,
            bitsPerComponent: 8, bytesPerRow: pixelSize * 4,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        let pitch: Float = 0.28 // ~16° tilt
        let cy = Float(cos(yaw)), sy = Float(sin(yaw))
        let cp = cos(pitch), sp = sin(pitch)
        let wF = Float(pixelSize), hF = Float(pixelSize)
        let scale = (wF * 0.72) / 24.0
        let camDist: Float = 68.0
        let bobY = Float(bob) * (wF / 44.0)
        let isMetal = rock.isGem || rock.isTreasure
        let sweep = Float(sin(yaw * 2.0)) * 10.5

        let hx = lx, hy = ly, hz = lz + 1.0
        let hLen = sqrt(hx * hx + hy * hy + hz * hz)
        let hnx = hx / hLen, hny = hy / hLen, hnz = hz / hLen

        @inline(__always)
        func rot(_ x: Float, _ y: Float, _ z: Float) -> (Float, Float, Float) {
            let x1 = x * cy + z * sy
            let z1 = -x * sy + z * cy
            return (x1, y * cp - z1 * sp, y * sp + z1 * cp)
        }
        @inline(__always)
        func proj(_ v: (Float, Float, Float)) -> (CGPoint, Float) {
            let (rx, ry, rz) = rot(v.0, v.1, v.2)
            let p = camDist / (camDist - rz)
            // CoreGraphics origin is bottom-left (Y up), matching our +Y up voxel space!
            return (CGPoint(x: CGFloat(wF * 0.5 + rx * scale * p), y: CGFloat(hF * 0.5 + ry * scale * p + bobY)), rz)
        }

        struct Quad {
            let z: Float
            let p0: CGPoint, p1: CGPoint, p2: CGPoint, p3: CGPoint
            let r: CGFloat, g: CGFloat, b: CGFloat
        }
        var quads: [Quad] = []
        quads.reserveCapacity(faces.count / 2)

        for f in faces {
            let (nx, ny, nz) = rot(f.nx, f.ny, f.nz)
            if nz <= -0.05 { continue }

            let (p0, z0) = proj(f.v0)
            let (p1, z1) = proj(f.v1)
            let (p2, z2) = proj(f.v2)
            let (p3, z3) = proj(f.v3)

            var factor: Float = 1.0
            var spec: Float = 0.0
            if !f.isK {
                let ndotl = max(0, nx * lx + ny * ly + nz * lz)
                // Crisp 3-band cel shading
                factor = ndotl > 0.65 ? 1.12 : ndotl > 0.25 ? 0.92 : 0.66
                if isMetal {
                    if f.isFrontBack {
                        let dist = abs((f.cx - f.cy * 0.6) - sweep)
                        if dist < 3.4 { spec += (1.0 - dist / 3.4) * 0.42 }
                    }
                    let ndoth = max(0, nx * hnx + ny * hny + nz * hnz)
                    if ndoth > 0.86 { spec += 0.35 }
                }
            }
            let r = CGFloat(min(255, max(0, f.r * factor + spec * 255))) / 255.0
            let g = CGFloat(min(255, max(0, f.g * factor + spec * 255))) / 255.0
            let b = CGFloat(min(255, max(0, f.b * factor + spec * 255))) / 255.0
            quads.append(Quad(z: (z0 + z1 + z2 + z3) * 0.25, p0: p0, p1: p1, p2: p2, p3: p3, r: r, g: g, b: b))
        }

        quads.sort { $0.z < $1.z }
        ctx.setAllowsAntialiasing(true)
        ctx.setLineWidth(0.6)
        ctx.setLineJoin(.round)

        for q in quads {
            ctx.beginPath()
            ctx.move(to: q.p0)
            ctx.addLine(to: q.p1)
            ctx.addLine(to: q.p2)
            ctx.addLine(to: q.p3)
            ctx.closePath()
            ctx.setFillColor(red: q.r, green: q.g, blue: q.b, alpha: 1)
            ctx.setStrokeColor(red: q.r, green: q.g, blue: q.b, alpha: 1)
            ctx.drawPath(using: .fillStroke)
        }
        return ctx.makeImage()
    }

    /// Renders one frame of a museum piece at `angle` (radians):
    /// - 20 Moon Rocks: crisp 44×44 orthographic 20×20×20 horizontal sprite stack.
    /// - Treasures, Gems, Fossils & Shells: 2× EPX rounded 24×24 true 3D voxel mesh.
    static func render(rock: MoonRock, angle: Double, bob: Double = 0, blinking: Bool = false, squashY: Double = 0.68, showShadow: Bool = true) -> CGImage? {
        if !hasStack(rock.id) {
            return renderEPXVoxels(rock: rock, yaw: angle, bob: bob, blinking: blinking, pixelSize: showShadow ? 220 : 96)
        }
        let vol = volume(for: rock, blinking: blinking)
        let buf = bufferSize
        var data = [UInt8](repeating: 0, count: buf * buf * 4)

        let ca = cos(angle), sa = sin(angle)
        let caF = Float(ca), saF = Float(sa)
        let cxBuf = Double(buf) / 2.0
        let cyBuf = Double(buf) / 2.0 + Double(size) * 0.44
        let halfS = Double(size - 1) / 2.0
        let bobPx = bob * (Double(size) / 16.0)

        // Soft pixel ground shadow
        if showShadow {
            let rad = Double(size) * 0.56
            let sy0 = cyBuf + Double(size) * 0.22
            for py in 0..<buf {
                let dy = (Double(py) - sy0) / (rad * squashY)
                if abs(dy) > 1.0 { continue }
                for px in 0..<buf {
                    let dx = (Double(px) - cxBuf) / rad
                    if dx * dx + dy * dy <= 1.0 {
                        let off = (py * buf + px) * 4
                        data[off] = 18; data[off + 1] = 10; data[off + 2] = 32; data[off + 3] = 100
                    }
                }
            }
        }

        // Stack 20 horizontal slices with 2× sub-slices (40 micro-steps) via inverse rotation
        let subSteps = 2
        let sweepPos = sin(angle * 1.6) * (Double(size) * 0.36)
        let sweepWidth = Double(size) * 0.11
        let span = Int(ceil(Double(size) * 0.78))

        // Half-vector for Blinn-Phong specular highlight
        let hx = lx, hy = ly, hz = lz + 1.0
        let hLen = sqrt(hx * hx + hy * hy + hz * hz)
        let hnx = hx / hLen, hny = hy / hLen, hnz = hz / hLen

        for i in 0..<(size * subSteps) {
            let yLayer = i / subSteps
            let layerY = cyBuf - Double(i) / Double(subSteps) + bobPx
            let sliceBase = yLayer * size * size

            let minY = max(1, Int(floor(layerY)) - span)
            let maxY = min(buf - 2, Int(ceil(layerY)) + span)
            let minX = max(1, Int(floor(cxBuf)) - span)
            let maxX = min(buf - 2, Int(ceil(cxBuf)) + span)

            for py in minY...maxY {
                let dy = (Double(py) - layerY) / squashY
                for px in minX...maxX {
                    let dx = Double(px) - cxBuf
                    let sx = Int((dx * ca + dy * sa + halfS).rounded())
                    let sz = Int((-dx * sa + dy * ca + halfS).rounded())
                    if sx < 0 || sx >= size || sz < 0 || sz >= size { continue }
                    let idx = sliceBase + sz * size + sx
                    let packed = vol.cells[idx]
                    if packed == 0 { continue }

                    let isMetal = (packed & 0x01000000) != 0
                    let hasGlow = (packed & 0x04000000) != 0
                    let r0 = Float((packed >> 16) & 0xFF)
                    let g0 = Float((packed >> 8) & 0xFF)
                    let b0 = Float(packed & 0xFF)

                    // Rotate precomputed 3D normal around Y
                    let onx = vol.nx[idx], ony = vol.ny[idx], onz = vol.nz[idx]
                    let rnx = onx * caF - onz * saF
                    let rny = ony
                    let rnz = onx * saF + onz * caF
                    let ndotl = max(0, rnx * lx + rny * ly + rnz * lz)

                    // Crisp 3-band pixel-art cel shading (Shadow / Mid / Bright)
                    let raw = ndotl * vol.ao[idx] + (hasGlow ? 0.35 : 0.0)
                    let factor: Float = raw > 0.64 ? 1.12 : raw > 0.28 ? 0.90 : 0.62

                    var spec: Float = 0
                    if isMetal {
                        let ndoth = max(0, rnx * hnx + rny * hny + rnz * hnz)
                        if ndoth > 0.86 { spec += 0.42 }
                        let dist = abs((dx * 0.85 - Double(yLayer) * 0.5 + halfS * 0.5) - sweepPos)
                        if dist < sweepWidth {
                            spec += Float(1.0 - dist / sweepWidth) * 0.34
                        }
                    }

                    // Subtle cool-tinted shadow for rich pixel-art contrast
                    let shadowTint = max(0, 0.72 - factor) * 26.0
                    let off = (py * buf + px) * 4
                    data[off]     = UInt8(min(255, max(0, Int((r0 * factor + spec * 255 - shadowTint * 0.30).rounded()))))
                    data[off + 1] = UInt8(min(255, max(0, Int((g0 * factor + spec * 255 - shadowTint * 0.15).rounded()))))
                    data[off + 2] = UInt8(min(255, max(0, Int((b0 * factor + spec * 255 + shadowTint * 0.55).rounded()))))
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

    // MARK: - 20 Simplified Iconic 20×20×20 Moon Rock Recipes

    private static func px(_ hex: UInt32, metal: Bool = false, glow: Bool = false) -> UInt32 {
        hex | (metal ? 0x01000000 : 0x02000000) | (glow ? 0x04000000 : 0)
    }
    private static func h3(_ x: Double, _ y: Double, _ z: Double) -> Double { sqrt(x * x + y * y + z * z) }
    private static func h2(_ x: Double, _ y: Double) -> Double { sqrt(x * x + y * y) }

    private static let builders: [String: (Double, Double, Double) -> UInt32?] = [
        // Original 8 — bold, clean simplified shapes
        "moon_pebble": { x, y, z in
            if h3(x, y * 1.05, z) > 5.9 { return nil }
            let craters: [(Double, Double, Double, Double)] = [
                (2.8, 1.8, 3.8, 2.0), (-3.0, -1.2, 3.4, 1.9), (3.2, -1.2, -3.4, 2.0), (-2.6, 2.0, -3.6, 2.0)
            ]
            for (cx, cy, cz, cr) in craters where h3(x - cx, y - cy, z - cz) < cr { return nil }
            return px(0xB4B4C4)
        },
        "crater_crystal": { x, y, z in
            if y <= -2.4 && y >= -6.2 && h2(x, z) <= 5.8 { return px(0x8E8E9E) }
            let spires: [(Double, Double, Double, Double, UInt32, UInt32)] = [
                (0, 0, 7.0, 2.5, 0x6EAAFA, 0xE0F4FF),
                (-2.9, 1.2, 4.0, 1.8, 0x3C7FD8, 0xBFE2FF),
                (2.8, -1.2, 4.6, 1.8, 0x6EAAFA, 0xFFFFFF)
            ]
            for (sx, sz, topY, rad, col, tip) in spires {
                if y < -2.6 || y > topY { continue }
                let t = (y + 2.6) / (topY + 2.6)
                let w = rad * (1.0 - t * 0.72)
                if abs(x - sx) + abs(z - sz) <= w * 1.3 {
                    return px(t > 0.7 ? tip : col, metal: true, glow: t > 0.7)
                }
            }
            return nil
        },
        "starlight_opal": { x, y, z in
            if h3(x, y * 1.04, z) > 5.8 { return nil }
            let w = sin(x * 0.55 + y * 0.55) + cos(z * 0.55)
            if w > 0.9 { return px(0xFFFFFF, metal: true, glow: true) }
            if w > 0.1 { return px(0xB8F0FF, metal: true) }
            if w > -0.6 { return px(0xFFB8E6, metal: true) }
            return px(0xC8B8FF, metal: true)
        },
        "lunar_geode": { x, y, z in
            if h3(x, y, z) > 6.2 { return nil }
            if z > 1.8 {
                if h2(x - 1.4, y - 0.4) < 1.5 && z < 4.2 { return px(0xE8D4FF, metal: true, glow: true) }
                if h2(x + 1.5, y + 0.8) < 1.4 && z < 3.8 { return px(0xFFFFFF, metal: true, glow: true) }
                return nil
            }
            if z > 0.2 && h2(x, y) < 4.3 { return px(0xA260F5, metal: true, glow: true) }
            return px(0x8E8E9E)
        },
        "moon_pearl": { x, y, z in
            let r = h3(x, y, z)
            if r > 5.1 { return nil }
            return px(r > 4.0 && y > 1.4 && x < 1.0 ? 0xFFFFFF : 0xECE8F6, metal: true, glow: y > 2.0)
        },
        "glow_moonstone": { x, y, z in
            let ey = (y + 0.4) / 6.0
            if ey < -1.0 || ey > 1.0 { return nil }
            let taper = max(0.18, 1.0 - ey * 0.52)
            let er = h2(x, z) / (4.5 * taper)
            if er * er + ey * ey > 1.0 { return nil }
            return px(ey > 0.25 ? 0xB8FFF4 : 0x5FD8C8, metal: true, glow: true)
        },
        "comet_shard": { x, y, z in
            let head = h3(x - 1.6, y - 1.6, z)
            if head <= 3.7 { return px(head < 2.3 ? 0xFFFFFF : 0x8CC8FF, metal: true, glow: true) }
            let t = (-x - y) / 7.8
            if t >= 0.0 && t <= 1.25 {
                let perp = h2(x - y, z * 1.25)
                if perp <= (1.25 - t) * 2.8 {
                    return px(t > 0.55 ? 0xFF8A3D : 0xFFE25A, metal: true, glow: true)
                }
            }
            return nil
        },
        "rainbow_meteorite": { x, y, z in
            if h3(x, y * 1.04, z) > 5.8 { return nil }
            let bands: [UInt32] = [0x9B5CF0, 0x3C7FD8, 0x5CC870, 0xFFE25A, 0xFF8A3D, 0xE84A5A]
            let idx = min(bands.count - 1, max(0, Int(((y + 5.5) / 11.0) * Double(bands.count))))
            return px(bands[idx], metal: true)
        },
        // New 12 — bold, clean simplified shapes
        "lunar_cheese_rock": { x, y, z in
            if h3(x, y, z) > 6.0 { return nil }
            let craters: [(Double, Double, Double, Double)] = [
                (2.8, 1.8, 3.8, 2.2), (-3.2, -1.2, 3.2, 2.1), (3.2, -1.4, -3.4, 2.2), (-2.5, 2.2, -3.6, 2.2)
            ]
            for (cx, cy, cz, cr) in craters where h3(x - cx, y - cy, z - cz) < cr { return nil }
            return px(0xF6CA38)
        },
        "eclipse_stone": { x, y, z in
            if h3(x, y, z) <= 4.1 { return px(0x282242, metal: true) }
            let rXY = h2(x, y)
            if abs(z) < 1.0 && rXY >= 5.0 && rXY <= 6.8 { return px(0xFFE052, metal: true, glow: true) }
            return nil
        },
        "nebula_orb": { x, y, z in
            if h3(x, y, z) > 5.8 { return nil }
            let swirl = sin(atan2(z, x) * 2.0 + y * 0.45)
            if swirl > 0.3 { return px(0x5CE8FF, metal: true, glow: true) }
            if swirl > -0.35 { return px(0xFF6BC8, metal: true) }
            return px(0x7432D8, metal: true)
        },
        "saturn_pebble": { x, y, z in
            let a = 0.34
            let rx = x * cos(a) + y * sin(a)
            let ry = -x * sin(a) + y * cos(a)
            let ringR = h2(rx, z)
            if abs(ry) < 0.85 && ringR >= 5.0 && ringR <= 7.4 { return px(0xF5CE58, metal: true) }
            if h3(x, y, z) <= 4.4 { return px(0xD68456) }
            return nil
        },
        "alien_egg_rock": { x, y, z in
            let nr = h2(x, z)
            if y <= -1.8 && y >= -6.0 && nr <= 6.0 && nr >= (y > -3.8 ? 3.4 : 0) { return px(0x7A7890) }
            let ey = (y - 0.5) / 5.5
            if ey >= -1.0 && ey <= 1.0 {
                let er = h2(x, z) / (4.1 * (1.0 - ey * 0.22))
                if er * er + ey * ey <= 1.0 {
                    let spot = sin(x * 0.9) * cos(y * 0.9) * sin(z * 0.9)
                    return px(spot > 0.35 ? 0xC4FF94 : 0x5CD85A, glow: spot > 0.35)
                }
            }
            return nil
        },
        "meteor_iron": { x, y, z in
            let d = abs(x) * 0.8 + abs(y) * 0.85 + abs(z) * 0.8
            if d > 6.6 || h3(x, y, z) > 5.8 { return nil }
            if x > 2.2 && y < 0.8 && z > 1.0 { return px(0xFF8A32, metal: true, glow: true) }
            return px(0x98A2B8, metal: true)
        },
        "solar_flare_shard": { x, y, z in
            let oct = abs(x) * 1.15 + abs(y) * 0.82 + abs(z) * 1.15
            if oct <= 6.0 {
                if oct < 2.6 { return px(0xFFFFFF, metal: true, glow: true) }
                if oct < 4.2 { return px(0xFFE24A, metal: true, glow: true) }
                return px(0xFF6A24, metal: true, glow: true)
            }
            return nil
        },
        "void_basalt": { x, y, z in
            let cols: [(Double, Double, Double, Double)] = [
                (0.0, 0.0, 6.2, 2.6), (-3.0, 1.4, 3.6, 2.3), (3.0, -1.2, 4.4, 2.3)
            ]
            for (cx, cz, topY, rad) in cols {
                if y < -6.0 || y > topY { continue }
                let dx = abs(x - cx), dz = abs(z - cz)
                if max(dx, dz * 0.866 + dx * 0.5) <= rad {
                    return px(y > topY - 1.2 ? 0x9CA4BE : 0x4C5068, metal: true)
                }
            }
            return nil
        },
        "stardust_cluster": { x, y, z in
            if y <= -2.2 && y >= -6.0 && h2(x, z) <= 5.6 { return px(0x363062, metal: true) }
            let sy = y - 1.5
            let oct = abs(x) + abs(sy) * 0.85 + abs(z)
            if oct <= 5.0 { return px(oct < 2.2 ? 0xFFF8B8 : 0xFFD83A, metal: true, glow: true) }
            return nil
        },
        "frozen_comet_ice": { x, y, z in
            let facet = abs(x) * 0.9 + abs(y) * 0.78 + abs(z) * 0.9
            if facet <= 6.2 && h3(x, y * 0.9, z) <= 5.9 {
                return px(y > 2.2 ? 0xE6FAFF : 0x7CD0FA, metal: true, glow: y > 2.2)
            }
            return nil
        },
        "plasma_core": { x, y, z in
            if h3(x, y, z) > 5.8 { return nil }
            let v1 = abs(sin(x * 0.55 + y * 0.55) + cos(z * 0.6))
            if v1 < 0.35 { return px(0x4AF0FF, metal: true, glow: true) }
            if v1 > 1.45 { return px(0xFF62D8, metal: true, glow: true) }
            return px(0x463862)
        },
        "galaxy_fossil": { x, y, z in
            let r = h2(x, z)
            if h3(x, y, z) < 2.8 { return px(0xFFFFFF, metal: true, glow: true) }
            if abs(y) <= 1.25 && r >= 2.2 && r <= 7.0 {
                let ang = atan2(z, x)
                if sin(ang * 2.0 - r * 0.72) > -0.05 {
                    return px(r < 4.8 ? 0xF062D0 : 0x5CE0FF, metal: true, glow: true)
                }
            }
            return nil
        }
    ]
}

/// Interactive 3D sprite-stacked view of any museum piece (moon rock, gem, treasure, fossil or shell).
struct MoonRockStackView: View {
    let rock: MoonRock
    var size: CGFloat = 240
    var angle: Double
    var bob: Double = 0
    var blinking = false
    var sparkle = true

    var body: some View {
        ZStack {
            if let img = MoonRockStack.render(rock: rock, angle: angle, bob: bob, blinking: blinking) {
                Image(decorative: img, scale: 1)
                    .interpolation(MoonRockStack.hasStack(rock.id) ? .none : .medium)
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
                    PixelIconView(icon: .sparkle, size: size * 0.2)
                        .opacity(on ? 1 : 0.2)
                        .offset(x: -size * 0.04, y: size * 0.04)
                }
            }
        }
    }
}

/// 3D museum display piece: renders a static cached frame off the main thread when idle,
/// and spins smoothly in 3D when the pet approaches (`spinning == true`).
struct SpinningMuseumPiece: View {
    let rock: MoonRock
    var size: CGFloat = 54
    var spinning = false
    @State private var staticImage: CGImage?

    private var phase: Int {
        var h = 0
        for b in rock.id.utf8 { h = (h &* 31 &+ Int(b)) & 0xFFFF }
        return h % 24
    }

    var body: some View {
        Group {
            if spinning {
                TimelineView(.animation(minimumInterval: 1 / 12)) { ctx in
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    let step = (Int(t * 9.0) + phase) % 24
                    let blinking = !rock.blink.isEmpty && Int(t / 0.45) % 2 == 1
                    frameView(MoonRockStack.cachedFrame(rock: rock, step: step, steps: 24, blinking: blinking, showShadow: false))
                        .overlay(alignment: .topTrailing) {
                            if rock.rarity >= .epic {
                                let on = Int(t / 0.45) % 3 != 0
                                PixelIconView(icon: .sparkle, size: 11)
                                    .opacity(on ? 1 : 0.2)
                                    .offset(x: -4, y: 5)
                            }
                        }
                }
            } else {
                frameView(staticImage ?? MoonRockStack.peekCachedFrame(rock: rock, step: phase, steps: 24, blinking: false, showShadow: false))
                    .overlay(alignment: .topTrailing) {
                        if rock.rarity >= .epic {
                            PixelIconView(icon: .sparkle, size: 11)
                                .opacity(0.85)
                                .offset(x: -4, y: 5)
                        }
                    }
                    .task(id: rock.id) {
                        if staticImage != nil { return }
                        if let cached = MoonRockStack.peekCachedFrame(rock: rock, step: phase, steps: 24, blinking: false, showShadow: false) {
                            staticImage = cached
                            return
                        }
                        let rockCopy = rock
                        let restStep = phase
                        let rendered = await Task.detached(priority: .userInitiated) {
                            MoonRockStack.cachedFrame(rock: rockCopy, step: restStep, steps: 24, blinking: false, showShadow: false)
                        }.value
                        staticImage = rendered
                    }
            }
        }
    }

    @ViewBuilder
    private func frameView(_ img: CGImage?) -> some View {
        if let img {
            Image(decorative: img, scale: 1)
                .interpolation(MoonRockStack.hasStack(rock.id) ? .none : .medium)
                .resizable()
                .frame(width: size, height: size)
        } else {
            MoonRockView(rock: rock, size: 34, sparkle: false)
        }
    }
}
