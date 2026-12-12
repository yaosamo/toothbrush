import SwiftUI

/// A museum room's colors. The scenery is drawn by `MuseumRoom`.
struct RoomStyle {
    /// Table: its top, the rim around it, its front and the shadow on it.
    let velvet, trim, table, tableDark: String
    /// Two floor tiles, and the path up the middle with its edges.
    let floorA, floorB, path, pathEdge: String
    /// The doorway seen from the lobby: its frame and the dark inside.
    let door, inside: String

    static func of(_ wing: Exhibit.Wing) -> RoomStyle {
        switch wing {
        case .moon: RoomStyle(velvet: "2A3A7C", trim: "C8D0E4", table: "8890A8", tableDark: "5C6480",
                              floorA: "A4A8B8", floorB: "9A9EB0", path: "B8BCCA", pathEdge: "868A9E", door: "8890A8", inside: "141A3C")
        case .treasure: RoomStyle(velvet: "8C2438", trim: "E8B83C", table: "8A5630", tableDark: "5E3A20",
                                  floorA: "8A6238", floorB: "7E5830", path: "A82C38", pathEdge: "E8B83C", door: "9A7448", inside: "3A2418")
        case .gems: RoomStyle(velvet: "3C1E6E", trim: "E4A8FF", table: "7A48B8", tableDark: "52308A",
                              floorA: "6A4A9C", floorB: "60428F", path: "8C68C4", pathEdge: "C49AF0", door: "A66CFF", inside: "2A1450")
        case .fossils: RoomStyle(velvet: "5C6E3A", trim: "D8C08C", table: "A87C4C", tableDark: "7A5630",
                                 floorA: "D8B27C", floorB: "D0A870", path: "B88A54", pathEdge: "8A6238", door: "A87C4C", inside: "4A3420")
        case .shells: RoomStyle(velvet: "1E6E8C", trim: "FFD8A8", table: "E89C84", tableDark: "B86C5C",
                                floorA: "F0DCA8", floorB: "E8D29A", path: "F8ECC8", pathEdge: "D4B87C", door: "3CA0D8", inside: "0E4470")
        }
    }
}

/// Pixel scenery for the rooms.
private enum Prop {
    static let palette: [Character: Color] = [
        "K": .ink, "W": .white, "w": Color(hex: "D8DCE8"), "g": Color(hex: "8C92A8"), "B": Color(hex: "3C8CE0"), "G": Color(hex: "4CB860"),
        "y": Color(hex: "F2BD2E"), "Y": Color(hex: "FFF099"), "o": Color(hex: "B87A14"), "r": Color(hex: "E8303A"), "R": Color(hex: "981C24"),
        "n": Color(hex: "8A5630"), "N": Color(hex: "5E3A20"), "b": Color(hex: "F4E8CC"), "d": Color(hex: "C8B088"),
        "p": Color(hex: "A65CF0"), "P": Color(hex: "E4C4FF"), "q": Color(hex: "6A2CB0"), "c": Color(hex: "40C8D8"), "C": Color(hex: "C0F8FF"), "t": Color(hex: "1E88A0"),
        "m": Color(hex: "FF5C9C"), "M": Color(hex: "FFC0DC"), "u": Color(hex: "B02868"), "f": Color(hex: "FF8A3D"), "F": Color(hex: "FFE25A"),
        "l": Color(hex: "2E9A50"), "L": Color(hex: "7CD66C"),
    ]

    static let earth = [
        "....BBBB....", "..BGGGBBBB..", ".BGGGGGBWWB.", ".BBGGGBBBBB.", "BBBBGBBBGGBB", "BWWBBBBGGGGB",
        "BBBGBBBGGGGB", "BBGGGBBBGGBB", ".BGGGBBBGBB.", ".BBGGBBBBBB.", "..BBGBBWWB..", "....BBBB....",
    ]
    static let lander = [
        "......KKKK......", ".....KwwwwK.....", "....KwWWwwgK....", "....KwKKKKgK....", "...KKwKBCKgKK...", "...KwwKBBKwgK...",
        "..KKKKKKKKKKKK..", "..KyYyyyyyyyoK..", "..KyYyyyyyyyoK..", "..KooooooooooK..", "..KKKKKKKKKKKK..", ".KgK..KggK..KgK.",
        ".KgK..KKKK..KgK.", "KgK..........KgK", "KKKK........KKKK",
    ]
    static let flag = ["KKKKKKKK", "KmmmmmmK", "KmmWWmmK", "KmWKKWmK", "KmmWWmmK", "KmmmmmmK", "KKKKKKKK", "Kg......", "Kg......", "Kg......", "Kg......", "Kg......"]
    static let torch = ["KKKKKK", "KNnnNK", ".KnnK.", ".KNNK.", ".KnnK.", "..KK.."]
    static let chest = [
        "..KKKKKKKKKKKK..", ".KnnnnyyyynnnnK.", "KnnnnnyyyynnnnnK", "KNNNNNNNNNNNNNNK", "KKyYyyYyyyYyyyKK", ".KYyyyYyYyyyYyK.",
        "KyyYyryyyyByyYyK", "KKKKKKKKKKKKKKKK", "KnnnnnKyyKnnnnnK", "KnnnnnyKKynnnnnK", "KnnnnnyyyynnnnnK", "KNNNNNNNNNNNNNNK", "KKKKKKKKKKKKKKKK",
    ]
    static let coins = [
        "......KKKK......", "....KKyYyyKK....", "...KyyyyYyyyK...", "..KyYyyoyyyYyK..", ".KyyyoyyyYyyyyK.", "KyYyyyyYyyyoyyyK", "KyyoyyYyyyyyyYyK", "KKKKKKKKKKKKKKKK",
    ]
    static let crystals = [
        ".......KK.......", "......KPpK......", "......KPpK..KK..", "..KK.KPppqKKCcK.", ".KMmKKPppqKKCctK", ".KMmuKPppqKCcctK", "KMmmuKPppqKCcctK",
        "KMmmuKPppqKCcctK", "KMmmuKPppqKCcctK", "KMmmuKPppqKCcctK", "KKKKKKKKKKKKKKKK",
    ]
    static let skeleton = [
        "........................bbbbbb..", ".......................bbKKbbbbb", ".......................bbKKbbbbb", ".......................bbbbbbbbb",
        "......................bbb.b.b.b.", ".....................bb.bb......", "b...................bb..bbbbbbb.", "bb..........bbbbbbbbbb..........",
        ".bb.......bbbdbdbdbdbbb.........", "..bbb...bbb.b.b.b.b.b.bbbb......", "...bbbbbb...b.b.b.b.b....bb.....", ".....bbb..bbb.b.b.b.b...b.......",
        ".........bbbbb..b.b.............", ".........bb.bbb.................", "........bb...bb.................", "........b.....bb................",
        "........bb....bb................", ".........b.....b................", ".......bbb...bbb................",
    ]
    static let fern = ["..l.....L..", "L..l...L..l", ".L.l.L.L.l.", "..LllL.Ll..", "L..LlLLl..L", ".LL.lLl.LL.", "...LLlLL...", "....LlL....", ".....l....."]
    static let seaweed = ["..L...", ".LL...", ".Ll..L", "..l.LL", "..ll.L", "L..l.l", "LL.lll", ".l.ll.", ".lll..", "..ll..", "..ll..", "..ll.."]
    static let coral = [
        "..m....m....m...", ".mM.m..mM.m.mM..", ".mm.mM.mm.mMmm..", "..mmmm.mmmmm.m..", "m..mmu..mmu..mM.", "mM..mmummu..mmm.", ".mmm.mmmu.mmmu..",
        "...mmmmmmmmu....", ".....mmmmu......", "......mmu.......", ".....mmmuu......",
    ]
    static let fish = [["..FFF...", "fFFFFF.f", "FKFFfFff", "FFFFfFff", "fFFFFF.f", "..FFF..."], ["..CCC...", "cCCCCC.c", "CKCCcCcc", "CCCCcCcc", "cCCCCC.c", "..CCC..."],
                       ["..MMM...", "mMMMMM.m", "MKMMmMmm", "MMMMmMmm", "mMMMMM.m", "..MMM..."]]

    static func draw(_ rows: [String], in c: GraphicsContext, at p: CGPoint, px: CGFloat, flip: Bool = false) {
        for (y, row) in rows.enumerated() {
            let n = row.count
            for (x, ch) in row.enumerated() {
                guard let color = palette[ch] else { continue }
                c.fill(Path(CGRect(x: p.x + CGFloat(flip ? n - 1 - x : x) * px, y: p.y + CGFloat(y) * px, width: px + 0.3, height: px + 0.3)), with: .color(color))
            }
        }
    }
}

/// The same "random" number 0..<1 every time, for scattering things.
private func scatter(_ i: Int, _ salt: Int) -> CGFloat {
    let v = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
    return CGFloat(v - v.rounded(.down))
}

/// What stands still in a part of the museum: wall, floor, scenery and the mat at the way out.
struct MuseumRoom: View {
    let layout: MuseumLayout

    var body: some View {
        let w = layout.size.width, h = layout.size.height
        ZStack(alignment: .topLeading) {
            Canvas { c, _ in
                let d = Painter(c: c, w: w, h: h, layout: layout)
                switch layout.room {
                case nil: d.lobby()
                case .moon: d.moon()
                case .treasure: d.treasure()
                case .gems: d.gems()
                case .fossils: d.fossils()
                case .shells: d.shells()
                }
                d.mat()
            }
            Text(layout.room == nil ? "EXIT" : "LOBBY").font(.pixel(13))
                .frame(width: MuseumLayout.doorHalfWidth * 2, height: 24)
                .offset(x: w / 2 - MuseumLayout.doorHalfWidth, y: h - 24)
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private struct Painter {
        let c: GraphicsContext
        let w, h: CGFloat
        let layout: MuseumLayout
        let wall = MuseumLayout.wall

        func fill(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hex: String, _ alpha: Double = 1) {
            c.fill(Path(CGRect(x: x, y: y, width: w, height: h)), with: .color(Color(hex: hex).opacity(alpha)))
        }

        func floor(_ a: String, _ b: String, tile: CGFloat = 26) {
            for (j, y) in stride(from: wall, to: h, by: tile).enumerated() {
                for (i, x) in stride(from: 0, to: w, by: tile).enumerated() { fill(x, y, tile, tile, (i + j) % 2 == 0 ? a : b) }
            }
        }

        func path(_ s: RoomStyle) {
            fill(w / 2 - 29, wall + 10, 58, h, s.pathEdge)
            fill(w / 2 - 25, wall + 14, 50, h, s.path)
        }

        /// The line where the wall meets the floor.
        func skirting(_ hex: String) {
            fill(0, wall - 12, w, 12, hex)
            fill(0, wall - 3, w, 3, "1B1B2A")
        }

        /// Spots on the floor, away from the path.
        func spots(_ n: Int, _ salt: Int) -> [CGPoint] {
            (0..<n).map { i in
                let x = 14 + scatter(i, salt) * (w / 2 - 70)
                return CGPoint(x: i % 2 == 0 ? x : w - x, y: wall + 20 + (CGFloat(i) + scatter(i, salt + 1)) / CGFloat(n) * (h - wall - 50))
            }
        }

        func mat() {
            let half = MuseumLayout.doorHalfWidth
            fill(w / 2 - half, h - 24, half * 2, 24, "1B1B2A")
            fill(w / 2 - half + 3, h - 21, half * 2 - 6, 18, "FFE7A8")
        }

        func lobby() {
            floor("EFE6D2", "DDD0B6")
            for x in stride(from: 0, to: w, by: 32) { fill(x, 0, 16, wall, "7A2C40"); fill(x + 16, 0, 16, wall, "843449") }
            fill(0, 0, w, 6, "D8A83C")
            fill(0, wall - 12, w, 12, "6A4226")
            fill(0, wall - 3, w, 3, "1B1B2A")
            // A carpet from the way out, branching to every door.
            let runs = layout.doors.map(\.x)
            if let a = runs.first, let b = runs.last {
                fill(a - 23, wall + 48, b - a + 46, 50, "D8A83C")
                for x in runs { fill(x - 23, wall, 46, 60, "D8A83C") }
                fill(w / 2 - 29, wall + 60, 58, h, "D8A83C")
                fill(a - 19, wall + 52, b - a + 38, 42, "B8303C")
                for x in runs { fill(x - 19, wall, 38, 60, "B8303C") }
                fill(w / 2 - 25, wall + 60, 50, h, "B8303C")
            }
            // The pet's statue corners: a potted plant each side.
            for x in [CGFloat(40), w - 84] {
                Prop.draw(Prop.fern, in: c, at: CGPoint(x: x, y: h - 112), px: 4)
                fill(x + 8, h - 78, 28, 24, "1B1B2A")
                fill(x + 11, h - 75, 22, 18, "D07C48")
                fill(x + 11, h - 75, 22, 5, "F4B484")
            }
        }

        func moon() {
            let s = RoomStyle.of(.moon)
            fill(0, 0, w, wall, "10142E")
            fill(0, wall * 0.55, w, wall * 0.45, "1A2048")
            for i in 0..<60 { fill(scatter(i, 1) * w, scatter(i, 2) * wall * 0.8, i % 5 == 0 ? 4 : 2, i % 5 == 0 ? 4 : 2, i % 7 == 0 ? "FFE7A8" : "FFFFFF", 0.8) }
            Prop.draw(Prop.earth, in: c, at: CGPoint(x: w - 112, y: 18), px: 6)
            // Hills on the horizon.
            for x in stride(from: CGFloat(0), to: w, by: 8) {
                let r = 22 + sin(x / 37) * 12 + sin(x / 13) * 5
                fill(x, wall - r, 8, r, "6A7088")
                fill(x, wall - r, 8, 4, "8C92A8")
            }
            floor(s.floorA, s.floorB, tile: 32)
            fill(0, wall, w, 4, "C0C4D0")
            for (i, p) in spots(13, 5).enumerated() {
                let r = 12 + scatter(i, 9) * 20
                c.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r * 0.5, width: r * 2, height: r)), with: .color(Color(hex: "747A90")))
                c.fill(Path(ellipseIn: CGRect(x: p.x - r + 3, y: p.y - r * 0.5 + 4, width: r * 2 - 4, height: r - 4)), with: .color(Color(hex: "888EA2")))
            }
            // Footprints up to the moon rock.
            for (i, y) in stride(from: h - 40, to: wall + 160, by: -17).enumerated() { fill(w / 2 + (i % 2 == 0 ? -12 : 4), y, 8, 10, "747A90") }
            Prop.draw(Prop.lander, in: c, at: CGPoint(x: 16, y: wall - 62), px: 5)
            Prop.draw(Prop.flag, in: c, at: CGPoint(x: w - 74, y: wall - 22), px: 5)
        }

        func treasure() {
            let s = RoomStyle.of(.treasure)
            fill(0, 0, w, wall, "4A4450")
            // Stone blocks.
            for (j, y) in stride(from: CGFloat(0), to: wall, by: 24).enumerated() {
                for (i, x) in stride(from: CGFloat(j % 2 == 0 ? 0 : -24), to: w, by: 48).enumerated() {
                    fill(x + 1.5, y + 1.5, 45, 21, scatter(i, j) > 0.5 ? "6E6674" : "645C6C")
                    fill(x + 1.5, y + 1.5, 45, 3, "857C8C")
                }
            }
            skirting("3A3440")
            // Planks.
            fill(0, wall, w, h, s.floorA)
            for (j, y) in stride(from: wall, to: h, by: 20).enumerated() {
                if j % 2 == 0 { fill(0, y, w, 20, s.floorB) }
                fill(0, y, w, 2, "5E3E20")
                for i in 0..<4 { fill((CGFloat(i) + scatter(j, i)) * w / 4, y, 2, 20, "5E3E20") }
            }
            path(s)
            for (i, p) in spots(26, 3).enumerated() {
                fill(p.x - 5, p.y - 4, 10, 8, "1B1B2A"); fill(p.x - 3.5, p.y - 2.5, 7, 5, i % 4 == 0 ? "D8DCE8" : "F2BD2E")
            }
            Prop.draw(Prop.coins, in: c, at: CGPoint(x: 14, y: wall - 32), px: 6)
            Prop.draw(Prop.chest, in: c, at: CGPoint(x: 118, y: wall - 56), px: 5)
            Prop.draw(Prop.chest, in: c, at: CGPoint(x: w - 198, y: wall - 56), px: 5)
            Prop.draw(Prop.coins, in: c, at: CGPoint(x: w - 110, y: wall - 32), px: 6)
            for x in MuseumAmbience.torches(w) { Prop.draw(Prop.torch, in: c, at: CGPoint(x: x - 12, y: 78), px: 4) }
            // A round vault door in the middle.
            for (r, hex) in [(CGFloat(58), "1B1B2A"), (54, "B8BCCA"), (44, "8890A0"), (40, "A8ACBC"), (14, "1B1B2A"), (11, "F2BD2E")] {
                c.fill(Path(ellipseIn: CGRect(x: w / 2 - r, y: 92 - r, width: r * 2, height: r * 2)), with: .color(Color(hex: hex)))
            }
            for k in 0..<8 {
                let a = Double(k) * .pi / 4
                fill(w / 2 + CGFloat(cos(a)) * 49 - 3, 92 + CGFloat(sin(a)) * 49 - 3, 6, 6, "5C6070")
                if k % 2 == 0 { fill(w / 2 + CGFloat(cos(a)) * 22 - 4, 92 + CGFloat(sin(a)) * 22 - 4, 8, 8, "F2BD2E") }
            }
        }

        func gems() {
            let s = RoomStyle.of(.gems)
            fill(0, 0, w, wall, "2A1450")
            // Rough rock, darker towards the top.
            for i in 0..<90 {
                let z = 16 + scatter(i, 4) * 34
                fill(scatter(i, 1) * w - 20, scatter(i, 2) * wall - 12, z * 1.5, z, i % 3 == 0 ? "38206A" : i % 3 == 1 ? "321A5E" : "241044", 0.8)
            }
            // Stalactites.
            for (i, x) in stride(from: CGFloat(0), to: w, by: 26).enumerated() {
                let n = 2 + Int(scatter(i, 7) * 5)
                for k in 0..<n { fill(x + CGFloat(k) * 2, CGFloat(k) * 8, 26 - CGFloat(k) * 4, 8, "170A30") }
            }
            floor(s.floorA, s.floorB)
            path(s)
            fill(0, wall - 4, w, 6, "170A30")
            for (i, x) in [CGFloat(8), 108, w - 188, w - 92].enumerated() {
                let px: CGFloat = i == 0 || i == 3 ? 6 : 5
                Prop.draw(Prop.crystals, in: c, at: CGPoint(x: x, y: wall + 2 - 11 * px), px: px, flip: i % 2 == 1)
            }
            // Crystals growing out of the floor along the sides, between the tables.
            for (i, y) in stride(from: wall + 160, to: h - 40, by: 165).enumerated() {
                Prop.draw(Prop.crystals, in: c, at: CGPoint(x: i % 2 == 0 ? 50 : 128, y: y), px: 3.5)
                Prop.draw(Prop.crystals, in: c, at: CGPoint(x: w - (i % 2 == 0 ? 170 : 96), y: y + 6), px: 3.5, flip: true)
            }
            // Little diamonds down the path.
            for y in stride(from: wall + 34, to: h - 30, by: 34) {
                for (dy, half) in [(CGFloat(-8), CGFloat(2)), (-4, 6), (0, 10), (4, 6), (8, 2)] { fill(w / 2 - half, y + dy, half * 2, 4, "C49AF0", 0.7) }
            }
            // A giant crystal glowing in the middle.
            for r in stride(from: CGFloat(80), to: 30, by: -12) {
                c.fill(Path(ellipseIn: CGRect(x: w / 2 - r, y: 104 - r, width: r * 2, height: r * 2)), with: .color(Color(hex: "C49AF0").opacity(0.1)))
            }
            Prop.draw(Prop.crystals, in: c, at: CGPoint(x: w / 2 - 64, y: wall + 2 - 88), px: 8)
            for (i, p) in spots(22, 8).enumerated() {
                let hex = ["FF9CC8", "8CF0FF", "E4C4FF", "FFE25A"][i % 4]
                fill(p.x - 4, p.y - 8, 8, 12, "1B1B2A", 0.5); fill(p.x - 2.5, p.y - 6.5, 5, 9, hex)
            }
        }

        func fossils() {
            let s = RoomStyle.of(.fossils)
            // Layers of earth, oldest at the bottom.
            let layers = ["7CB850", "8A5A34", "A8703C", "C08A50", "9A6A40", "B07C48"]
            var y: CGFloat = 0
            for (i, hex) in layers.enumerated() {
                let t: CGFloat = i == 0 ? 16 : (wall - 16) / 5 + 1
                for x in stride(from: CGFloat(0), to: w, by: 12) { fill(x, y + (i == 0 ? 0 : sin(x / 40 + CGFloat(i)) * 5), 12, t + 12, hex) }
                y += t - (i == 0 ? 0 : 1)
            }
            for i in 0..<34 { fill(scatter(i, 2) * w, 26 + scatter(i, 3) * (wall - 50), 8, 6, i % 2 == 0 ? "6E4628" : "D8B27C", 0.7) }
            // The big find.
            Prop.draw(Prop.skeleton, in: c, at: CGPoint(x: w / 2 - 96, y: 46), px: 6)
            floor(s.floorA, s.floorB, tile: 40)
            fill(0, wall - 4, w, 7, "6E4628")
            // A boardwalk.
            fill(w / 2 - 29, wall + 10, 58, h, s.pathEdge)
            for y in stride(from: wall + 12, to: h, by: 14) { fill(w / 2 - 26, y, 52, 11, s.path); fill(w / 2 - 26, y, 52, 3, "D0A46C") }
            // Three-toed tracks.
            for (i, p) in spots(16, 6).enumerated() where i % 3 != 2 {
                for (dx, dy) in [(CGFloat(-8), CGFloat(-8)), (0, -11), (8, -8), (-2, -2), (2, -2), (0, 3)] { fill(p.x + dx - 3, p.y + dy - 3, 7, 7, "B48A54") }
            }
            for x in [CGFloat(10), 84, w - 136, w - 60] { Prop.draw(Prop.fern, in: c, at: CGPoint(x: x, y: wall - 42), px: 5) }
            if let d = layout.display {
                // A dig in progress: a pit with a skeleton showing, roped off.
                fill(d.minX, d.minY, d.width, d.height, "1B1B2A")
                fill(d.minX + 3, d.minY + 3, d.width - 6, d.height - 6, "8A5A34")
                fill(d.minX + 3, d.minY + 3, d.width - 6, 10, "6E4628")
                Prop.draw(Prop.skeleton, in: c, at: CGPoint(x: d.midX - 64, y: d.minY + 9), px: 4)
                rope(d, post: "F4E8CC", line: "E8303A")
            }
        }

        private func rope(_ d: CGRect, post: String, line: String) {
            fill(d.minX, d.maxY - 16, d.width, 4, line)
            for k in 0..<4 {
                let x = d.minX + CGFloat(k) * (d.width - 8) / 3
                fill(x - 1, d.maxY - 25, 10, 28, "1B1B2A"); fill(x + 1.5, d.maxY - 22.5, 5, 23, post)
            }
        }

        func shells() {
            let s = RoomStyle.of(.shells)
            for (i, hex) in ["3CB4E8", "2EA0DC", "2490CC", "1C7EB8", "166CA4", "125C90"].enumerated() {
                fill(0, CGFloat(i) * wall / 6, w, wall / 6 + 1, hex)
            }
            // Light coming down.
            for i in 0..<5 {
                var ray = Path()
                let x = 20 + CGFloat(i) * w / 5
                ray.move(to: CGPoint(x: x, y: 0)); ray.addLine(to: CGPoint(x: x + 30, y: 0))
                ray.addLine(to: CGPoint(x: x + 4, y: wall)); ray.addLine(to: CGPoint(x: x - 50, y: wall)); ray.closeSubpath()
                c.fill(ray, with: .color(.white.opacity(0.1)))
            }
            floor(s.floorA, s.floorB, tile: 520)
            // Ripples in the sand.
            for (j, y) in stride(from: wall + 14, to: h, by: 22).enumerated() {
                for x in stride(from: CGFloat(0), to: w, by: 8) { fill(x, y + (sin((x + CGFloat(j) * 30) / 18) * 4).rounded(), 8, 3, "DCC288", 0.7) }
            }
            fill(w / 2 - 25, wall + 8, 50, h, s.path, 0.9)
            for (i, y) in stride(from: wall + 14, to: h - 30, by: 20).enumerated() {
                // The path is edged with pebbles.
                for x in [w / 2 - 31, w / 2 + 23] { fill(x, y + CGFloat(i % 2) * 3, 9, 8, "8C9AAC"); fill(x + 1, y + CGFloat(i % 2) * 3, 5, 3, "C4D0DC") }
            }
            for x in stride(from: CGFloat(0), to: w, by: 8) { fill(x, wall - 6 - (sin(x / 23) * 4).rounded(), 8, 14, s.floorA) }
            for (i, x) in [CGFloat(12), 46, 196, w - 226, w - 76, w - 42].enumerated() {
                Prop.draw(Prop.seaweed, in: c, at: CGPoint(x: x, y: wall - (i % 2 == 0 ? 68 : 54)), px: i % 2 == 0 ? 6 : 5, flip: i % 2 == 1)
            }
            Prop.draw(Prop.coral, in: c, at: CGPoint(x: 88, y: wall - 62), px: 6)
            Prop.draw(Prop.coral, in: c, at: CGPoint(x: w - 180, y: wall - 62), px: 6, flip: true)
            for (i, p) in spots(16, 2).enumerated() { fill(p.x - 4, p.y - 3, 8, 6, ["FFFFFF", "FFB8C8", "F4A070"][i % 3]); fill(p.x - 4, p.y + 2, 8, 2, "C8A868") }
            if let d = layout.display {
                // A coral garden.
                c.fill(Path(ellipseIn: CGRect(x: d.minX, y: d.maxY - 34, width: d.width, height: 38)), with: .color(Color(hex: "C8A868")))
                Prop.draw(Prop.seaweed, in: c, at: CGPoint(x: d.minX + 14, y: d.maxY - 72), px: 5)
                Prop.draw(Prop.coral, in: c, at: CGPoint(x: d.minX + 46, y: d.maxY - 78), px: 6)
                Prop.draw(Prop.seaweed, in: c, at: CGPoint(x: d.maxX - 40, y: d.maxY - 78), px: 5, flip: true)
            }
        }
    }
}

/// What moves in a room: twinkling stars, torch flames, glinting crystals, dust, fish and bubbles.
struct MuseumAmbience: View {
    let room: Exhibit.Wing
    let size: CGSize

    static func torches(_ w: CGFloat) -> [CGFloat] { [84, w / 2 - 88, w / 2 + 88, w - 84] }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1 / 12)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate
            Canvas { c, s in
                func dot(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ hex: String, _ alpha: Double = 1) {
                    c.fill(Path(CGRect(x: x - z / 2, y: y - z / 2, width: z, height: z)), with: .color(Color(hex: hex).opacity(alpha)))
                }
                func glint(_ x: CGFloat, _ y: CGFloat, _ phase: Double, _ hex: String = "FFFFFF") {
                    let a = max(0, sin(t * 2.2 + phase))
                    dot(x, y, 4, hex, a)
                    for (dx, dy) in [(-4.0, 0.0), (4, 0), (0, -4), (0, 4)] { dot(x + dx, y + dy, 3, hex, a * 0.7) }
                }
                let w = s.width, wall = s.height
                switch room {
                case .moon:
                    for i in 0..<9 { glint(20 + scatter(i, 21) * (w - 150), 14 + scatter(i, 22) * 80, Double(i) * 1.7) }
                    // A shooting star now and then.
                    let k = t.truncatingRemainder(dividingBy: 5) / 0.8
                    if k < 1 { for j in 0..<6 { dot(40 + CGFloat(k) * 220 - CGFloat(j) * 7, 20 + CGFloat(k) * 60 - CGFloat(j) * 2, 4, "FFFFFF", 1 - Double(j) / 6) } }
                case .treasure:
                    for (i, x) in MuseumAmbience.torches(w).enumerated() {
                        let f = Int(t * 8) + i * 3
                        for r in [CGFloat(48), 36, 24] {
                            c.fill(Path(ellipseIn: CGRect(x: x - r, y: 62 - r, width: r * 2, height: r * 2)), with: .color(Color(hex: "FFB43C").opacity(0.07 + 0.02 * Double(f % 3))))
                        }
                        for (y, z, hex) in [(70.0, 18.0, "E8482A"), (62, 14, "FF8A3D"), (54, 9, "FF8A3D"), (66, 9, "FFE25A")] {
                            dot(x + CGFloat((f + Int(y)) % 3 - 1) * 2, y - CGFloat(f % 2) * 2, z, hex)
                        }
                    }
                    for i in 0..<6 { glint(i < 3 ? 34 + CGFloat(i) * 60 : w - 40 - CGFloat(i - 3) * 58, wall - 24 - scatter(i, 5) * 20, Double(i) * 2.1, "FFF8D0") }
                case .gems:
                    for i in 0..<14 { glint(20 + scatter(i, 31) * (w - 40), 40 + scatter(i, 32) * (wall - 60), Double(i) * 1.3, ["FFFFFF", "FFC0DC", "C0F8FF"][i % 3]) }
                case .fossils:
                    for i in 0..<12 {
                        let p = (t * 0.07 + Double(scatter(i, 41))).truncatingRemainder(dividingBy: 1)
                        dot(scatter(i, 42) * w + CGFloat(sin(t * 0.8 + Double(i))) * 10, CGFloat(p) * wall, 4, "FFE8C0", 0.5 * sin(p * .pi))
                    }
                case .shells:
                    for i in 0..<5 {
                        let left = i % 2 == 0, span = w + 80
                        let x = (CGFloat(t) * (16 + CGFloat(i) * 5) + scatter(i, 51) * span).truncatingRemainder(dividingBy: span) - 40
                        Prop.draw(Prop.fish[i % 3], in: c, at: CGPoint(x: left ? w - x - 24 : x, y: 16 + CGFloat(i) * 21 + CGFloat(sin(t * 1.5 + Double(i))) * 4), px: 3.5, flip: !left)
                    }
                    for i in 0..<14 {
                        let p = (t * (0.12 + 0.06 * Double(scatter(i, 61))) + Double(scatter(i, 62))).truncatingRemainder(dividingBy: 1)
                        let z = 5 + scatter(i, 63) * 5
                        let r = CGRect(x: scatter(i, 64) * w + CGFloat(sin(t * 2 + Double(i))) * 4, y: wall * CGFloat(1 - p), width: z, height: z)
                        c.stroke(Path(r), with: .color(.white.opacity(0.75)), lineWidth: 2)
                    }
                }
            }
        }
        .frame(width: size.width, height: MuseumLayout.wall)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A door in the lobby, framed in its room's style, with the room's sign and how much of it has been found.
struct MuseumDoor: View {
    let door: MuseumLayout.Door
    let near: Bool
    /// Something arrived in there since the last visit.
    let news: Bool
    let onTap: () -> Void

    var body: some View {
        let s = RoomStyle.of(door.wing), size = MuseumLayout.Door.size
        VStack(spacing: 4) {
            Spacer(minLength: 0)
            Text(door.wing.title).font(.pixel(9)).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal, 3).frame(width: 72, height: 18)
                .background(Rectangle().fill(Color(hex: near ? "FFE36A" : "F0CC6A")))
                .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            ZStack {
                Rectangle().fill(Color.ink)
                Rectangle().fill(Color(hex: s.door)).padding(3)
                Rectangle().fill(Color.ink).padding(.horizontal, 8).padding(.top, 8)
                Rectangle().fill(Color(hex: s.inside)).padding(.horizontal, 10).padding(.top, 10)
                // The floor inside.
                Rectangle().fill(Color(hex: s.floorA)).frame(width: size.width - 20, height: 16).frame(maxHeight: .infinity, alignment: .bottom)
                VStack(spacing: 8) {
                    picture.frame(width: 38, height: 38)
                    Text("\(door.found)/\(door.total)").font(.pixel(9)).foregroundStyle(.white)
                }
                .padding(.top, 2)
            }
            .frame(width: size.width, height: size.height)
        }
        .overlay(alignment: .bottom) {
            if news {
                // Hops over the sign so it's noticed.
                TimelineView(.periodic(from: .now, by: 0.4)) { ctx in
                    NewBadge(size: 12).rotationEffect(.degrees(6))
                        .offset(y: -size.height - 26 - (Int(ctx.date.timeIntervalSinceReferenceDate / 0.4) % 2 == 0 ? 4 : 0))
                }
                .transition(.scale)
            }
        }
        .scaleEffect(near ? 1.05 : 1, anchor: .bottom)
        .animation(.spring(response: 0.25, dampingFraction: 0.5), value: near)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement()
        .accessibilityLabel("\(door.wing.roomName), \(door.found) of \(door.total) found")
        .accessibilityValue(news ? "new" : "")
        .accessibilityIdentifier("museum.door.\(door.wing)")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, onTap)
    }

    private var picture: some View {
        let rows = switch door.wing {
        case .moon: Prop.earth
        case .treasure: Prop.chest
        case .gems: Prop.crystals
        case .fossils: Prop.skull
        case .shells: Prop.fish[0]
        }
        return PixelSprite(rows: rows, palette: Prop.palette)
    }
}

private extension Prop {
    static let skull = ["..bbbbbb..", ".bbbbbbbb.", "bbKKbbbbbb", "bbKKbbbbbb", "bbbbbbbbbb", "bbbbbbbbb.", "b.b.b.bb..", "......bb..", "bbbbbbb..."]
}
