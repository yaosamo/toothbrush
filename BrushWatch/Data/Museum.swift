import CoreGraphics
import Foundation

/// One slot in the museum: what belongs there, and the piece itself once it's been found.
struct Exhibit: Identifiable, Equatable {
    enum Wing: Int, CaseIterable {
        case moon, treasure, gems, fossils, shells

        var title: String {
            switch self {
            case .moon: "MOON"
            case .treasure: "TREASURE"
            case .gems: "GEMS"
            case .fossils: "FOSSILS"
            case .shells: "SEASHELLS"
            }
        }

        /// Where to look for a missing piece.
        var hint: String {
            switch self {
            case .moon: "Fly to the Moon to find it"
            case .treasure: "Dig it up with the Treasure Detector"
            case .fossils: "Dig in the Forest, Jungle, Volcano or Winter"
            case .shells: "Dig at the Beach, Coral Reef or Pirate Deck"
            case .gems: "Hidden somewhere: try lasers, kung fu, piano or the tractor"
            }
        }
    }

    let id: String
    let wing: Wing
    let rock: MoonRock?

    static func == (a: Exhibit, b: Exhibit) -> Bool { a.id == b.id && a.rock?.id == b.rock?.id }
}

/// The museum's floor plan, in points: a hall bigger than the screen with rows of tables, seen from the front
/// and a little above. Positions are where things touch the floor. The door is at the bottom.
struct MuseumLayout {
    struct Table: Identifiable {
        let id: Int
        let wing: Exhibit.Wing
        let slots: [Exhibit]
        /// The whole table as drawn: the top with its slots, then the front panel.
        let frame: CGRect

        /// The floor that's off limits: where it stands, plus a step in front so the panda's head doesn't
        /// cover the piece it came to see.
        var footprint: CGRect { CGRect(x: frame.minX, y: frame.maxY - 40, width: frame.width, height: 72) }
        func slotX(_ i: Int) -> CGFloat { frame.minX + frame.width * (CGFloat(i) + 0.5) / CGFloat(slots.count) }
    }

    static let perTable = 5
    static let slotWidth: CGFloat = 38, tableHeight: CGFloat = 76
    static let width: CGFloat = 520, wallHeight: CGFloat = 130, rowPitch: CGFloat = 165
    static let doorHalfWidth: CGFloat = 34
    /// Half the panda's feet.
    static let footHalf: CGFloat = 13

    let tables: [Table]
    let size: CGSize

    var doorX: CGFloat { size.width / 2 }
    /// Just inside the door.
    var entrance: CGPoint { CGPoint(x: doorX, y: size.height - 46) }

    init(exhibits: [Exhibit]) {
        var tables: [Table] = []
        var bottom = Self.wallHeight + 100
        for wing in Exhibit.Wing.allCases {
            let all = exhibits.filter { $0.wing == wing }
            let groups = stride(from: 0, to: all.count, by: Self.perTable).map { Array(all[$0..<min($0 + Self.perTable, all.count)]) }
            // Two tables a row, either side of the carpet, which stays clear up to the moon rock at the far end.
            for row in stride(from: 0, to: groups.count, by: 2) {
                let pair = Array(groups[row..<min(row + 2, groups.count)])
                for (i, slots) in pair.enumerated() {
                    let w = max(CGFloat(slots.count) * Self.slotWidth + 8, 92)
                    let center = wing == .moon && pair.count == 1 ? Self.width / 2 : Self.width * (i == 0 ? 0.25 : 0.75)
                    tables.append(Table(id: tables.count, wing: wing, slots: slots,
                                        frame: CGRect(x: center - w / 2, y: bottom - Self.tableHeight, width: w, height: Self.tableHeight)))
                }
                bottom += Self.rowPitch
            }
        }
        self.tables = tables
        size = CGSize(width: Self.width, height: bottom - Self.rowPitch + 150)
    }

    func isFree(_ p: CGPoint) -> Bool {
        guard p.x >= Self.footHalf + 6, p.x <= size.width - Self.footHalf - 6,
              p.y >= Self.wallHeight + 14, p.y <= size.height - 4 else { return false }
        return !tables.contains { $0.footprint.insetBy(dx: -Self.footHalf, dy: -4).contains(p) }
    }

    /// Walks from `p` by `d`, sliding along whatever is in the way.
    func walk(from p: CGPoint, by d: CGVector) -> CGPoint {
        var p = p
        if isFree(CGPoint(x: p.x + d.dx, y: p.y)) { p.x += d.dx }
        if isFree(CGPoint(x: p.x, y: p.y + d.dy)) { p.y += d.dy }
        return p
    }

    /// Standing in the doorway.
    func atDoor(_ p: CGPoint) -> Bool { p.y > size.height - 16 && abs(p.x - doorX) < Self.doorHalfWidth }

    /// The slot the panda is standing at, in front of the table or behind it.
    func exhibit(near p: CGPoint) -> Exhibit? {
        var best: (Exhibit, CGFloat)?
        for t in tables where (t.footprint.minY - 34...t.footprint.maxY + 42).contains(p.y) {
            for (i, e) in t.slots.enumerated() {
                let d = abs(p.x - t.slotX(i))
                if d < max(24, t.frame.width / CGFloat(t.slots.count) / 2 + 8), d < best?.1 ?? .infinity { best = (e, d) }
            }
        }
        return best?.0
    }

    /// How much to shift the hall so the panda stays in view.
    func camera(for p: CGPoint, view: CGSize) -> CGPoint {
        func axis(_ at: CGFloat, _ view: CGFloat, _ world: CGFloat) -> CGFloat {
            view >= world ? (world - view) / 2 : min(max(at - view / 2, 0), world - view)
        }
        return CGPoint(x: axis(p.x, view.width, size.width), y: axis(p.y - 30, view.height, size.height))
    }
}
