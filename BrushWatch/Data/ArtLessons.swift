import CoreGraphics
import Foundation

/// A drawing lesson for the Art trick: a picture built up in small steps, each a few lines to trace.
/// Everything is on a 100×100 sheet, y down.
struct ArtLesson: Identifiable {
    enum Level: Int, CaseIterable {
        case beginner = 1
        case artist = 2
        case master = 3

        var title: String {
            switch self {
            case .beginner: "EASY"
            case .artist: "MEDIUM"
            case .master: "MASTERPIECES"
            }
        }

        var subtitle: String {
            switch self {
            case .beginner: "Simple shapes to warm up"
            case .artist: "Animals, faces & 3D"
            case .master: "Famous art from history!"
            }
        }

        var colorHex: String {
            switch self {
            case .beginner: "5CC870"
            case .artist: "3C7FD8"
            case .master: "A65CF0"
            }
        }
    }

    struct Step {
        /// What to draw, in a few words.
        let hint: String
        /// The lines to trace, each as closely spaced points.
        let lines: [[CGPoint]]
    }

    let id: String
    let name: String
    let level: Level
    let steps: [Step]

    static func find(_ id: String) -> ArtLesson? { all.first { $0.id == id } }
    static func lessons(in level: Level) -> [ArtLesson] { all.filter { $0.level == level } }

    // MARK: Pen

    private typealias Pt = (Double, Double)

    /// Straight lines from point to point.
    private static func line(_ p: Pt...) -> [CGPoint] { spaced(p.map { CGPoint(x: $0.0, y: $0.1) }) }

    /// A smooth curve through the points.
    private static func curve(_ p: Pt...) -> [CGPoint] {
        let q = p.map { CGPoint(x: $0.0, y: $0.1) }
        var out: [CGPoint] = []
        for i in 0..<(q.count - 1) {
            let a = q[max(i - 1, 0)], b = q[i], c = q[i + 1], d = q[min(i + 2, q.count - 1)]
            for k in 0..<12 {
                let t = CGFloat(k) / 12, t2 = t * t, t3 = t2 * t
                func axis(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
                    0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t3)
                }
                out.append(CGPoint(x: axis(a.x, b.x, c.x, d.x), y: axis(a.y, b.y, c.y, d.y)))
            }
        }
        return spaced(out + [q[q.count - 1]])
    }

    /// Part of an oval, in degrees: 0 is right, 90 down.
    private static func arc(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ from: Double = -90, _ to: Double = 270) -> [CGPoint] {
        spaced((0...60).map { k in
            let a = (from + (to - from) * Double(k) / 60) * .pi / 180
            return CGPoint(x: x + rx * cos(a), y: y + ry * sin(a))
        })
    }

    private static func mirrored(_ l: [CGPoint]) -> [CGPoint] { l.map { CGPoint(x: 100 - $0.x, y: $0.y) } }
    /// A line and its mirror image on the other side.
    private static func both(_ l: [CGPoint]) -> [[CGPoint]] { [l, mirrored(l)] }

    /// Evenly spaced points along a path.
    static func spaced(_ p: [CGPoint], by gap: CGFloat = 1.5) -> [CGPoint] {
        guard var last = p.first else { return [] }
        var out = [last]
        for q in p.dropFirst() {
            var d = hypot(q.x - last.x, q.y - last.y)
            while d >= gap {
                last = CGPoint(x: last.x + (q.x - last.x) * gap / d, y: last.y + (q.y - last.y) * gap / d)
                out.append(last)
                d = hypot(q.x - last.x, q.y - last.y)
            }
        }
        return out
    }

    // MARK: Lessons

    static let all: [ArtLesson] = [
        // MARK: Level 1 — Easy
        ArtLesson(id: "sun", name: "Happy Sun", level: .beginner, steps: [
            Step(hint: "A big bright circle in the middle", lines: [arc(50, 50, 22, 22)]),
            Step(hint: "Sunbeams pointing up, down, left and right", lines: [
                line((50, 23), (50, 8)), line((50, 77), (50, 92)),
                line((23, 50), (8, 50)), line((77, 50), (92, 50)),
            ]),
            Step(hint: "Four more rays in the corners", lines: [
                line((31, 31), (19, 19)), line((69, 31), (81, 19)),
                line((31, 69), (19, 81)), line((69, 69), (81, 81)),
            ]),
            Step(hint: "Two happy eyes and a big sunny smile", lines: both(arc(42, 46, 3, 3)) + [curve((38, 56), (50, 65), (62, 56))]),
        ]),
        ArtLesson(id: "apple", name: "Apple", level: .beginner, steps: [
            Step(hint: "One side of the apple, like a big C", lines: [curve((50, 36), (40, 29), (26, 31), (17, 46), (20, 66), (32, 84), (42, 88), (50, 84))]),
            Step(hint: "Now the other side", lines: [mirrored(curve((50, 36), (40, 29), (26, 31), (17, 46), (20, 66), (32, 84), (42, 88), (50, 84)))]),
            Step(hint: "A little stem on top", lines: [curve((50, 36), (50, 26), (45, 14))]),
            Step(hint: "And a leaf", lines: [curve((51, 25), (60, 13), (78, 11), (72, 24), (51, 25))]),
            Step(hint: "A shiny spot makes it look juicy", lines: [curve((27, 54), (27, 46), (34, 40))]),
        ]),
        ArtLesson(id: "flower", name: "Flower", level: .beginner, steps: [
            Step(hint: "A circle in the middle", lines: [arc(50, 34, 9, 9)]),
            Step(hint: "Petals all around it", lines: (0..<6).map { k in
                let a = Double(k) * 60 - 90, r = a * .pi / 180
                return arc(50 + 17 * cos(r), 34 + 17 * sin(r), 9, 9, a - 118, a + 118)
            }),
            Step(hint: "A long stem", lines: [curve((50, 61), (47, 76), (50, 94))]),
            Step(hint: "Two leaves", lines: [curve((48, 82), (36, 69), (20, 70), (32, 84), (48, 82)), curve((49, 76), (60, 62), (78, 62), (66, 77), (49, 76))]),
        ]),
        ArtLesson(id: "house", name: "House", level: .beginner, steps: [
            Step(hint: "Two walls and the floor", lines: [line((22, 46), (22, 90), (78, 90), (78, 46))]),
            Step(hint: "A big triangle roof", lines: [line((10, 46), (50, 12), (90, 46), (10, 46))]),
            Step(hint: "A door with a knob", lines: [line((42, 90), (42, 64), (58, 64), (58, 90)), arc(54, 78, 1.5, 1.5)]),
            Step(hint: "A window on each side", lines: both(line((27, 56), (37, 56), (37, 68), (27, 68), (27, 56)))),
            Step(hint: "A chimney, and smoke", lines: [line((68, 27), (68, 14), (78, 14), (78, 35)), curve((73, 10), (80, 6), (87, 10), (94, 5))]),
        ]),
        ArtLesson(id: "rocket", name: "Rocket", level: .beginner, steps: [
            Step(hint: "One side, curving to a point", lines: [curve((50, 7), (36, 25), (33, 48), (35, 70))]),
            Step(hint: "The other side, and close the bottom", lines: [mirrored(curve((50, 7), (36, 25), (33, 48), (35, 70))), line((35, 70), (65, 70))]),
            Step(hint: "A round window", lines: [arc(50, 36, 8, 8)]),
            Step(hint: "Fins", lines: both(line((33, 50), (17, 70), (17, 84), (35, 70)))),
            Step(hint: "Fire! Blast off!", lines: [curve((41, 71), (40, 84), (50, 95), (60, 84), (59, 71))]),
        ]),

        // MARK: Level 2 — Medium
        ArtLesson(id: "cube", name: "3D Cube", level: .artist, steps: [
            Step(hint: "First, a square", lines: [line((14, 37), (62, 37), (62, 85), (14, 85), (14, 37))]),
            Step(hint: "Three slanted lines, all the same way", lines: [line((14, 37), (37, 14)), line((62, 37), (85, 14)), line((62, 85), (85, 62))]),
            Step(hint: "Join them up. It pops out of the page!", lines: [line((37, 14), (85, 14), (85, 62))]),
            Step(hint: "Lines on the side make a shadow", lines: [line((68, 74), (68, 36)), line((74, 68), (74, 30)), line((80, 62), (80, 24))]),
        ]),
        ArtLesson(id: "eye", name: "Eye", level: .artist, steps: [
            Step(hint: "The top of the eye, like a hill", lines: [curve((8, 54), (28, 36), (50, 30), (72, 36), (92, 54))]),
            Step(hint: "The bottom, like a bowl", lines: [curve((8, 54), (28, 70), (50, 76), (72, 70), (92, 54))]),
            Step(hint: "A big circle in the middle", lines: [arc(50, 53, 19, 19)]),
            Step(hint: "A small circle inside it", lines: [arc(50, 53, 9, 9)]),
            Step(hint: "A sparkle makes it look alive", lines: [arc(61, 43, 3.5, 3.5)]),
            Step(hint: "And eyelashes", lines: [line((50, 29), (50, 12))] + both(line((32, 33), (27, 17))) + both(line((18, 43), (8, 30)))),
        ]),
        ArtLesson(id: "fish", name: "Fish", level: .artist, steps: [
            Step(hint: "A long round body", lines: [arc(42, 52, 30, 20)]),
            Step(hint: "A tail like a triangle", lines: [line((71, 48), (92, 32), (92, 74), (71, 57))]),
            Step(hint: "An eye and a smile", lines: [arc(26, 46, 3.5, 3.5), curve((14, 56), (20, 60), (26, 58))]),
            Step(hint: "Fins on top and underneath", lines: [curve((34, 33), (46, 16), (60, 35)), curve((40, 72), (48, 85), (56, 70))]),
            Step(hint: "Scales, like little waves", lines: [curve((44, 40), (50, 46), (44, 52)), curve((44, 52), (50, 58), (44, 64)), curve((56, 44), (62, 51), (56, 58))]),
            Step(hint: "Blub, blub: bubbles!", lines: [arc(9, 34, 4, 4), arc(16, 17, 5.5, 5.5)]),
        ]),
        ArtLesson(id: "cat", name: "Little Cat", level: .artist, steps: [
            Step(hint: "A round head", lines: [arc(50, 38, 25, 20)]),
            Step(hint: "Two pointy ears", lines: both(line((28, 28), (29, 8), (43, 19)))),
            Step(hint: "Two eyes", lines: both(arc(41, 35, 3.5, 5))),
            Step(hint: "A tiny nose and a smile", lines: [line((47, 43), (53, 43), (50, 46), (47, 43))] + both(curve((50, 46), (46, 51), (40, 49)))),
            Step(hint: "Whiskers!", lines: both(line((22, 40), (6, 36))) + both(line((22, 46), (6, 49)))),
            Step(hint: "A soft round body", lines: [curve((36, 56), (28, 72), (30, 89), (50, 92), (70, 89), (72, 72), (64, 56))]),
            Step(hint: "And a curly tail", lines: [curve((71, 84), (85, 84), (91, 72), (84, 61))]),
        ]),
        ArtLesson(id: "panda", name: "Panda", level: .artist, steps: [
            Step(hint: "A big round face. That's me!", lines: [arc(50, 54, 35, 31)]),
            Step(hint: "Two round ears", lines: both(arc(23, 25, 12, 12, 100, 350))),
            Step(hint: "Dark patches around the eyes", lines: both(arc(36, 49, 8, 10))),
            Step(hint: "Eyes inside them", lines: both(arc(38, 49, 3, 3.5))),
            Step(hint: "A nose and a happy mouth", lines: [arc(50, 61, 5, 3.5)] + both(curve((50, 65), (45, 71), (38, 69)))),
            Step(hint: "Rosy cheeks", lines: both(arc(26, 65, 4.5, 3))),
        ]),
        ArtLesson(id: "butterfly", name: "Butterfly", level: .artist, steps: [
            Step(hint: "A long thin body", lines: [arc(50, 53, 4, 22)]),
            Step(hint: "Big wings on top", lines: both(curve((46, 42), (34, 18), (13, 13), (9, 34), (24, 50), (46, 52)))),
            Step(hint: "Smaller wings below", lines: both(curve((46, 56), (28, 56), (16, 70), (26, 87), (40, 78), (47, 64)))),
            Step(hint: "Curly antennae", lines: both(curve((49, 31), (45, 17), (36, 9)))),
            Step(hint: "Spots, the same on both sides", lines: both(arc(24, 31, 6, 6)) + both(arc(30, 70, 4, 4))),
        ]),

        // MARK: Level 3 — Masterpieces (Famous Art!)
        ArtLesson(id: "mona_lisa", name: "Mona Lisa", level: .master, steps: [
            Step(hint: "Start with a gentle oval face", lines: [arc(50, 31, 14, 18)]),
            Step(hint: "Long flowing hair framing her face", lines: both(curve((50, 10), (32, 14), (26, 32), (24, 54), (30, 62)))),
            Step(hint: "Calm eyes looking right at you", lines: both(arc(44, 29, 3, 2)) + both(curve((39, 25), (44, 24), (48, 25)))),
            Step(hint: "A soft nose and that famous mysterious smile", lines: [curve((50, 29), (49, 36), (52, 37)), curve((44, 42), (50, 44), (56, 42))]),
            Step(hint: "Her shoulders and Renaissance dress", lines: [
                curve((30, 62), (20, 74), (18, 92)),
                curve((70, 62), (80, 74), (82, 92)),
                curve((36, 56), (50, 65), (64, 56)),
            ]),
            Step(hint: "Her hands folded peacefully in front", lines: [
                curve((28, 86), (44, 78), (62, 81), (70, 88)),
                curve((34, 92), (50, 86), (66, 91)),
            ]),
            Step(hint: "Distant hills and a winding path behind her", lines: [
                curve((6, 46), (16, 41), (24, 45)),
                curve((75, 44), (84, 38), (94, 44)),
            ]),
        ]),
        ArtLesson(id: "starry_night", name: "Starry Night", level: .master, steps: [
            Step(hint: "A giant swirling wind across the sky", lines: [
                curve((10, 34), (26, 22), (44, 30), (54, 42), (42, 48), (34, 40)),
                curve((46, 24), (62, 18), (74, 28), (66, 38)),
            ]),
            Step(hint: "A glowing crescent moon in the corner", lines: [
                arc(82, 20, 10, 10, -55, 145),
                curve((87, 12), (80, 19), (74, 26)),
            ]),
            Step(hint: "Swirling stars shining bright", lines: [arc(22, 16, 6, 6), arc(56, 14, 5, 5), arc(46, 56, 4.5, 4.5)]),
            Step(hint: "Rolling hills under the night sky", lines: [
                curve((6, 70), (34, 62), (62, 70), (94, 62)),
                curve((6, 86), (48, 80), (94, 88)),
            ]),
            Step(hint: "A tall wavy cypress tree reaching up", lines: [
                curve((14, 93), (12, 66), (16, 36), (22, 18), (26, 38), (29, 68), (28, 93)),
            ]),
            Step(hint: "A little village and church steeple", lines: [
                line((54, 82), (54, 68), (60, 52), (66, 68), (66, 82)),
                line((72, 83), (72, 74), (82, 74), (82, 83)),
                line((70, 74), (77, 68), (84, 74)),
            ]),
        ]),
        ArtLesson(id: "great_wave", name: "Great Wave", level: .master, steps: [
            Step(hint: "The giant curling crest of the wave", lines: [
                curve((8, 66), (18, 34), (42, 14), (66, 18), (74, 34), (62, 42)),
            ]),
            Step(hint: "Foam claws reaching out at the tip", lines: [
                curve((62, 42), (76, 42), (84, 32)),
                curve((68, 28), (82, 24), (90, 18)),
                curve((52, 24), (62, 32), (58, 44)),
            ]),
            Step(hint: "The sweeping curve underneath the wave", lines: [
                curve((8, 86), (26, 62), (48, 48), (62, 54), (78, 72), (92, 64)),
            ]),
            Step(hint: "A brave little boat riding the swell", lines: [
                curve((26, 74), (46, 72), (64, 62)),
                curve((28, 78), (48, 78), (64, 66)),
            ]),
            Step(hint: "Snowy Mount Fuji far in the distance", lines: [
                curve((58, 86), (72, 70), (78, 62), (84, 70), (94, 86)),
                line((74, 68), (78, 71), (82, 68)),
            ]),
            Step(hint: "Rolling sea foam along the bottom", lines: [
                curve((8, 92), (24, 84), (40, 92), (56, 86), (72, 93), (92, 89)),
            ]),
        ]),
        ArtLesson(id: "sunflowers", name: "Sunflowers", level: .master, steps: [
            Step(hint: "A round vase sitting on the table", lines: [
                curve((36, 56), (28, 72), (32, 90), (68, 90), (72, 72), (64, 56)),
                line((36, 56), (64, 56)),
            ]),
            Step(hint: "A line across the vase and the table", lines: [
                line((30, 72), (70, 72)),
                line((8, 86), (30, 86)),
                line((70, 86), (92, 86)),
            ]),
            Step(hint: "One big sunflower in the center", lines: [
                arc(50, 26, 9, 9),
                arc(50, 26, 16, 16),
            ]),
            Step(hint: "Two sunny blooms on the left and right", lines: [
                arc(26, 36, 6, 6), arc(26, 36, 12, 12),
                arc(74, 34, 6, 6), arc(74, 34, 12, 12),
            ]),
            Step(hint: "Stems dipping down into the vase", lines: [
                line((50, 42), (50, 56)),
                curve((32, 46), (40, 52), (44, 56)),
                curve((68, 45), (60, 51), (56, 56)),
            ]),
            Step(hint: "Drooping leaves on the sides", lines: [
                curve((36, 52), (22, 50), (14, 58), (28, 60)),
                curve((64, 52), (78, 48), (86, 56), (72, 58)),
            ]),
        ]),
        ArtLesson(id: "girl_pearl", name: "Pearl Earring", level: .master, steps: [
            Step(hint: "Her face turned gently to the side", lines: [
                curve((46, 26), (34, 34), (32, 48), (38, 60), (50, 62), (60, 54), (62, 38)),
            ]),
            Step(hint: "The wrapped blue turban around her head", lines: [
                curve((32, 36), (32, 18), (52, 12), (72, 20), (74, 42), (62, 50)),
                curve((34, 28), (52, 22), (70, 30)),
            ]),
            Step(hint: "The long tail of the headscarf draping down", lines: [
                curve((72, 36), (82, 52), (80, 74), (68, 82), (64, 64)),
            ]),
            Step(hint: "Bright eyes glancing over her shoulder", lines: [
                arc(40, 42, 3, 2.5), arc(52, 42, 3, 2.5),
                curve((36, 37), (41, 36), (44, 37)),
                curve((49, 37), (53, 36), (56, 37)),
            ]),
            Step(hint: "A little nose and soft parted lips", lines: [
                curve((44, 43), (42, 49), (46, 50)),
                curve((41, 55), (46, 57), (51, 55)),
            ]),
            Step(hint: "The famous gleaming pearl earring and collar", lines: [
                arc(61, 57, 4.5, 4.5),
                curve((38, 60), (26, 74), (20, 92)),
                curve((56, 62), (68, 76), (76, 92)),
                curve((36, 72), (50, 78), (62, 72)),
            ]),
        ]),
    ]
}

/// A drawing made in the Art trick: the lines as drawn, small enough to keep in the save file.
struct Artwork: Codable, Equatable {
    struct Line: Codable, Equatable {
        /// A paint color (an index into `Artwork.paints`), or nil for the pencil.
        var paint: Int?
        /// Free drawing's tools: nil for a lesson's coloring (a marker, `Artwork.coloringWidth` thick).
        var brush: Brush?
        var width: Double?
        /// x, y, x, y... in tenths on the 100×100 sheet.
        var points: [Int] = []

        mutating func add(_ p: CGPoint) {
            let x = Int((min(max(p.x, 0), 100) * 10).rounded()), y = Int((min(max(p.y, 0), 100) * 10).rounded())
            if points.count >= 2, abs(points[points.count - 2] - x) + abs(points[points.count - 1] - y) < 8 { return }
            points += [x, y]
        }

        var path: [CGPoint] {
            stride(from: 0, to: points.count - 1, by: 2).map { CGPoint(x: CGFloat(points[$0]) / 10, y: CGFloat(points[$0 + 1]) / 10) }
        }
    }

    enum Brush: String, Codable, CaseIterable { case marker, crayon, spray }

    /// How thick lines are, on the 100×100 sheet.
    static let widths: [Double] = [2, 5, 10, 18], coloringWidth = 8.0

    var lines: [Line] = []

    static let paints = ["E8303A", "FF8A3D", "FFD83C", "5CC84C", "2E8A4C", "4CB8F0", "3458C8", "A65CF0", "FF8CC4", "8A5630", "FFFFFF", "1B1B2A"]
}

/// One go at a lesson: checks the traced lines and moves through the steps, then on to coloring.
@MainActor
@Observable
final class ArtSession {
    /// nil: free drawing, straight to the paints.
    let lesson: ArtLesson?
    private(set) var art = Artwork()
    private(set) var step = 0
    /// For each line of this step, which of its points have been drawn over.
    private(set) var covered: [[Bool]] = []
    var paint = 0
    /// Free drawing's tools.
    var brush = Artwork.Brush.marker
    var width = Artwork.widths[1]
    /// Where this step's (or the coloring's) lines begin: undo goes back no further.
    @ObservationIgnored private var stepStart = 0
    @ObservationIgnored private var drawing = false

    /// How near a guide line counts as on it, and how much of it has to be drawn. Generous, for small hands.
    static let near: CGFloat = 7, enough = 0.85

    init(_ lesson: ArtLesson?) {
        self.lesson = lesson
        startStep()
    }

    var current: ArtLesson.Step? { lesson.flatMap { step < $0.steps.count ? $0.steps[step] : nil } }
    var coloring: Bool { current == nil }
    var canUndo: Bool { art.lines.count > stepStart }

    /// The first line of this step still to be drawn.
    var nextLine: [CGPoint]? { current?.lines.enumerated().first { !isDone($0.offset) }?.element }
    private func isDone(_ i: Int) -> Bool { Double(covered[i].count { $0 }) >= Self.enough * Double(covered[i].count) }

    func draw(to p: CGPoint) {
        if !drawing {
            drawing = true
            art.lines.append(lesson == nil ? .init(paint: paint, brush: brush, width: width) : .init(paint: coloring ? paint : nil))
        }
        let from = art.lines[art.lines.count - 1].path.last ?? p
        art.lines[art.lines.count - 1].add(p)
        cover(from, p)
    }

    /// The finger lifted. True if that finished the step.
    @discardableResult
    func lift() -> Bool {
        guard drawing else { return false }
        drawing = false
        guard let current, current.lines.indices.allSatisfy(isDone) else { return false }
        step += 1
        startStep()
        return true
    }

    func undo() {
        guard canUndo else { return }
        drawing = false
        art.lines.removeLast()
        resetCover()
        for l in art.lines[stepStart...] {
            let p = l.path
            for (a, b) in zip([p.first].compactMap { $0 } + p, p) { cover(a, b) }
        }
    }

    private func startStep() {
        stepStart = art.lines.count
        resetCover()
    }

    private func resetCover() { covered = current?.lines.map { Array(repeating: false, count: $0.count) } ?? [] }

    /// Marks the guide points near the bit just drawn, from `a` to `b`.
    private func cover(_ a: CGPoint, _ b: CGPoint) {
        guard let current else { return }
        let dx = b.x - a.x, dy = b.y - a.y, len2 = dx * dx + dy * dy
        for (i, line) in current.lines.enumerated() {
            for (k, g) in line.enumerated() where !covered[i][k] {
                let u = len2 > 0 ? min(max(((g.x - a.x) * dx + (g.y - a.y) * dy) / len2, 0), 1) : 0
                if hypot(g.x - a.x - dx * u, g.y - a.y - dy * u) < Self.near { covered[i][k] = true }
            }
        }
    }
}
