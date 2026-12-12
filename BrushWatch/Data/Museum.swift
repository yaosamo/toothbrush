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

        /// The room's name on its door and over its tables.
        var roomName: String {
            switch self {
            case .moon: "MOON ROOM"
            case .treasure: "TREASURE VAULT"
            case .gems: "CRYSTAL CAVE"
            case .fossils: "DINO DIG"
            case .shells: "UNDER THE SEA"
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

/// The floor plan of one part of the museum, in points: the lobby, with a door to each room in its far wall, or a
/// room with rows of tables. Seen from the front and a little above; positions are where things touch the floor.
/// The way out is at the bottom: from a room back to the lobby, from the lobby back home.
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

    /// A door in the lobby's far wall.
    struct Door: Identifiable {
        let wing: Exhibit.Wing
        let found: Int, total: Int
        let x: CGFloat
        var id: Exhibit.Wing { wing }
        static let size = CGSize(width: 62, height: 104)
    }

    static let perTable = 5
    static let slotWidth: CGFloat = 38, tableHeight: CGFloat = 76
    static let wall: CGFloat = 190, rowPitch: CGFloat = 165
    static let doorHalfWidth: CGFloat = 48
    /// Half the panda's feet.
    static let footHalf: CGFloat = 13

    /// Which room this is (nil: the lobby).
    let room: Exhibit.Wing?
    let tables: [Table]
    let doors: [Door]
    /// Where there's no second table: something to look at instead, which blocks the way like a table.
    let display: CGRect?
    let size: CGSize

    var doorX: CGFloat { size.width / 2 }
    /// Just inside the door.
    var entrance: CGPoint { CGPoint(x: doorX, y: size.height - 46) }

    static func lobby(_ exhibits: [Exhibit]) -> MuseumLayout {
        // Narrow enough to see every door at once.
        let width: CGFloat = 396, pitch: CGFloat = 76
        let doors = Exhibit.Wing.allCases.enumerated().map { i, wing in
            let all = exhibits.filter { $0.wing == wing }
            return Door(wing: wing, found: all.count { $0.rock != nil }, total: all.count,
                        x: width / 2 + (CGFloat(i) - 2) * pitch)
        }
        return MuseumLayout(room: nil, tables: [], doors: doors, display: nil, size: CGSize(width: width, height: wall + 310))
    }

    static func room(_ wing: Exhibit.Wing, _ exhibits: [Exhibit]) -> MuseumLayout {
        let all = exhibits.filter { $0.wing == wing }
        let groups = stride(from: 0, to: all.count, by: perTable).map { Array(all[$0..<min($0 + perTable, all.count)]) }
        // A single table (the moon rock's) stands in the middle of a small room. Otherwise two tables a row, either
        // side of the path.
        let single = groups.count == 1, width: CGFloat = single ? 396 : 520
        var tables: [Table] = [], display: CGRect?, bottom = wall + (single ? 125 : 105)
        for row in stride(from: 0, to: groups.count, by: 2) {
            for (i, slots) in groups[row..<min(row + 2, groups.count)].enumerated() {
                let w = max(CGFloat(slots.count) * slotWidth + 8, 92)
                tables.append(Table(id: tables.count, wing: wing, slots: slots,
                                    frame: CGRect(x: width * (single ? 0.5 : i == 0 ? 0.25 : 0.75) - w / 2, y: bottom - tableHeight, width: w, height: tableHeight)))
            }
            if !single, row + 1 == groups.count {
                display = CGRect(x: width * 0.75 - 90, y: bottom - 90, width: 180, height: 90)
            }
            bottom += rowPitch
        }
        return MuseumLayout(room: wing, tables: tables, doors: [], display: display,
                            size: CGSize(width: width, height: bottom - rowPitch + (single ? 185 : 150)))
    }

    func isFree(_ p: CGPoint) -> Bool {
        guard p.x >= Self.footHalf + 6, p.x <= size.width - Self.footHalf - 6,
              p.y >= Self.wall + 14, p.y <= size.height - 4 else { return false }
        if let d = display, CGRect(x: d.minX, y: d.maxY - 46, width: d.width, height: 50).insetBy(dx: -Self.footHalf, dy: -4).contains(p) { return false }
        return !tables.contains { $0.footprint.insetBy(dx: -Self.footHalf, dy: -4).contains(p) }
    }

    /// Walks from `p` by `d`, sliding along whatever is in the way.
    func walk(from p: CGPoint, by d: CGVector) -> CGPoint {
        var p = p
        if isFree(CGPoint(x: p.x + d.dx, y: p.y)) { p.x += d.dx }
        if isFree(CGPoint(x: p.x, y: p.y + d.dy)) { p.y += d.dy }
        return p
    }

    /// The lobby door the panda is standing in front of.
    func door(near p: CGPoint) -> Door? {
        p.y < Self.wall + 60 ? doors.first { abs($0.x - p.x) < Door.size.width / 2 + 4 } : nil
    }
    /// Up against a lobby door: walking on goes through it.
    func door(entering p: CGPoint) -> Door? { p.y < Self.wall + 20 ? door(near: p) : nil }
    /// Just outside a room's door, in the lobby.
    func outside(_ wing: Exhibit.Wing) -> CGPoint {
        CGPoint(x: doors.first { $0.wing == wing }?.x ?? doorX, y: Self.wall + 44)
    }

    /// Standing on the mat at the way out, or near enough beside it.
    func atDoor(_ p: CGPoint) -> Bool { p.y > size.height - 16 && abs(p.x - doorX) < Self.doorHalfWidth + 22 }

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
