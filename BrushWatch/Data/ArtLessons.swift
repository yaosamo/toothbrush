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

        // MARK: Level 3 — Masterpieces (Famous Art & Fine Studies!)
        ArtLesson(id: "hand", name: "Hand", level: .master, steps: [
            Step(hint: "Start with the wrist and a soft palm shape", lines: [
                curve((36, 94), (37, 78), (31, 60), (35, 48), (65, 46), (71, 62), (64, 78), (64, 94)),
            ]),
            Step(hint: "The thumb curving out to the side", lines: [
                curve((33, 66), (22, 60), (14, 48), (16, 40), (24, 42), (33, 52)),
            ]),
            Step(hint: "Index and middle fingers reaching tall", lines: [
                curve((34, 48), (32, 26), (34, 15), (41, 15), (43, 26), (44, 46)),
                curve((44, 46), (45, 20), (47, 9), (54, 9), (56, 20), (55, 46)),
            ]),
            Step(hint: "Ring finger and little pinky stepping down", lines: [
                curve((55, 46), (58, 24), (60, 14), (66, 15), (67, 25), (64, 47)),
                curve((64, 47), (70, 32), (73, 25), (79, 26), (79, 34), (71, 56)),
            ]),
            Step(hint: "Zoom in! Draw neat fingernails on each tip", lines: [
                curve((16, 45), (17, 42), (21, 43)),
                curve((35, 19), (37.5, 16.5), (40, 19)),
                curve((48, 13), (50.5, 10.5), (53, 13)),
                curve((61, 18), (63, 15.8), (65.5, 18.5)),
                curve((74, 29), (76, 27), (78, 29.5)),
            ]),
            Step(hint: "Tiny knuckle creases where the fingers bend", lines: [
                line((35, 31), (41, 31)),
                line((47, 27), (54, 27)),
                line((59, 30), (65, 30)),
                line((70, 39), (75, 40)),
                line((22, 50), (26, 47)),
            ]),
            Step(hint: "Curved lines across the palm", lines: [
                curve((35, 58), (44, 65), (46, 78)),
                curve((65, 58), (54, 60), (44, 56)),
            ]),
        ]),
        ArtLesson(id: "mona_lisa", name: "Mona Lisa", level: .master, steps: [
            Step(hint: "Draw a soft egg shape for her face — narrower at the chin", lines: [
                curve((35, 28), (35, 39), (41, 49), (50, 53), (59, 49), (65, 39), (65, 28)),
            ]),
            Step(hint: "Part her hair in the middle and sweep it softly past her cheeks", lines: [
                curve((50, 17), (41, 19), (35, 28), (33, 40), (35, 52)),
                curve((50, 17), (59, 19), (65, 28), (67, 40), (65, 52)),
                curve((50, 10), (34, 12), (26, 26), (24, 44), (27, 60)),
                curve((50, 10), (66, 12), (74, 26), (76, 44), (73, 60)),
                curve((30, 22), (28, 36), (30, 50)),
                curve((70, 22), (72, 36), (70, 50)),
            ]),
            Step(hint: "Zoom in! Almond eyes, eyelids, irises, and soft brows", lines: [
                curve((38, 33), (42, 30.5), (46, 33)),
                curve((38, 33), (42, 35), (46, 33)),
                curve((38.5, 29.8), (42, 28.5), (45.5, 29.8)),
                arc(42, 33, 1.8, 1.8),
                curve((54, 33), (58, 30.5), (62, 33)),
                curve((54, 33), (58, 35), (62, 33)),
                curve((54.5, 29.8), (58, 28.5), (61.5, 29.8)),
                arc(58, 33, 1.8, 1.8),
                curve((37, 26.8), (42, 25.4), (47, 26.8)),
                curve((53, 26.8), (58, 25.4), (63, 26.8)),
            ]),
            Step(hint: "Zoom in! Delicate nose and her famous Cupid's-bow smile", lines: [
                curve((50, 33), (48.6, 39), (50.5, 41), (52.5, 40)),
                curve((48.2, 40.5), (49.2, 41.2)),
                curve((44, 45.2), (47.5, 44.6), (50, 45.2), (52.5, 44.6), (56, 45.2)),
                curve((44, 45.5), (47.5, 46.4), (50, 46.1), (52.5, 46.4), (56, 45.5)),
                curve((46.8, 48.2), (50, 49.0), (53.2, 48.2)),
            ]),
            Step(hint: "Her neck, sloping shoulders, and pleated Renaissance dress", lines: [
                curve((43, 51), (42, 59)),
                curve((57, 51), (58, 59)),
                curve((27, 60), (16, 72), (14, 93)),
                curve((73, 60), (84, 72), (86, 93)),
                curve((36, 59), (50, 69), (64, 59)),
                curve((38, 63), (50, 72), (62, 63)),
            ]),
            Step(hint: "Zoom in! Her folded hands with resting fingers", lines: [
                curve((25, 84), (39, 77), (56, 79), (68, 86)),
                curve((34, 91), (48, 85), (64, 88), (74, 93)),
                curve((54, 79), (62, 82), (67, 86)),
                curve((51, 82), (59, 85), (64, 88)),
                curve((47, 84), (55, 87), (60, 90)),
            ]),
            Step(hint: "A balcony railing and winding Tuscan hills behind her", lines: [
                line((6, 55), (24, 55)),
                line((76, 55), (94, 55)),
                curve((6, 42), (14, 34), (24, 41)),
                curve((76, 40), (85, 32), (94, 42)),
                curve((10, 54), (16, 49), (12, 45), (18, 41)),
            ]),
        ]),
        ArtLesson(id: "starry_night", name: "Starry Night", level: .master, steps: [
            Step(hint: "One big sweeping wind curl across the night sky", lines: [
                curve((10, 34), (26, 20), (48, 24), (56, 38), (46, 46), (36, 40), (40, 31)),
                curve((48, 22), (66, 18), (74, 30), (65, 38)),
            ]),
            Step(hint: "A glowing crescent moon in the top corner", lines: [
                arc(83, 18, 9.5, 9.5, -50, 150),
                curve((88, 10), (81, 18), (75, 25)),
            ]),
            Step(hint: "Bright glowing stars with halos around them", lines: [
                arc(20, 15, 4, 4), arc(20, 15, 8, 8),
                arc(54, 13, 3.5, 3.5), arc(54, 13, 7, 7),
                arc(40, 56, 3.5, 3.5),
            ]),
            Step(hint: "Rolling hills across the bottom", lines: [
                curve((6, 70), (34, 62), (62, 70), (94, 62)),
                curve((6, 86), (48, 80), (94, 88)),
            ]),
            Step(hint: "A tall wavy cypress tree reaching up into the stars", lines: [
                curve((14, 93), (11, 66), (16, 36), (22, 18), (27, 38), (29, 68), (28, 93)),
            ]),
            Step(hint: "A cozy village and tall church steeple", lines: [
                line((54, 82), (54, 68), (60, 50), (66, 68), (66, 82)),
                line((72, 83), (72, 74), (84, 74), (84, 83)),
                line((70, 74), (78, 67), (86, 74)),
            ]),
        ]),
        ArtLesson(id: "great_wave", name: "Great Wave", level: .master, steps: [
            Step(hint: "The giant curling arch of the wave", lines: [
                curve((8, 66), (18, 34), (42, 14), (66, 18), (74, 34), (62, 42)),
            ]),
            Step(hint: "Foam claws reaching out at the crest", lines: [
                curve((62, 42), (76, 42), (84, 32)),
                curve((68, 28), (82, 24), (90, 18)),
                curve((52, 24), (62, 32), (58, 44)),
            ]),
            Step(hint: "The deep sweeping curve underneath the wave", lines: [
                curve((8, 86), (26, 62), (48, 48), (62, 54), (78, 72), (92, 64)),
            ]),
            Step(hint: "A brave little wooden boat riding the swell", lines: [
                curve((26, 74), (46, 72), (64, 62)),
                curve((28, 78), (48, 78), (64, 66)),
            ]),
            Step(hint: "Snowy Mount Fuji peeking in the distance", lines: [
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
            Step(hint: "A stripe on the vase and the table edge", lines: [
                line((30, 72), (70, 72)),
                line((8, 86), (30, 86)),
                line((70, 86), (92, 86)),
            ]),
            Step(hint: "One big sunflower right in the center", lines: [arc(50, 26, 8.5, 8.5)] + (0..<8).map { k in
                let a = Double(k) * 45 - 90, r = a * .pi / 180
                return arc(50 + 13 * cos(r), 26 + 13 * sin(r), 5.5, 5.5, a - 110, a + 110)
            }),
            Step(hint: "Two sunny blooms on the left and right", lines: [
                arc(24, 38, 6, 6), arc(24, 38, 11.5, 11.5),
                arc(76, 36, 6, 6), arc(76, 36, 11.5, 11.5),
            ]),
            Step(hint: "Stems dipping down into the vase", lines: [
                line((50, 44), (50, 56)),
                curve((31, 47), (40, 52), (44, 56)),
                curve((69, 46), (60, 51), (56, 56)),
            ]),
            Step(hint: "Two drooping leaves on the sides", lines: [
                curve((36, 52), (22, 50), (14, 58), (28, 60)),
                curve((64, 52), (78, 48), (86, 56), (72, 58)),
            ]),
        ]),
        ArtLesson(id: "girl_pearl", name: "Pearl Earring", level: .master, steps: [
            Step(hint: "Her face turned gently over her shoulder", lines: [
                curve((42, 24), (32, 34), (31, 46), (37, 57), (46, 59), (56, 53), (60, 40)),
            ]),
            Step(hint: "The wrapped turban sitting high around her head", lines: [
                curve((33, 33), (33, 18), (51, 10), (70, 16), (74, 34), (60, 44)),
                curve((33, 32), (48, 22), (69, 27)),
            ]),
            Step(hint: "The long scarf tail draping gracefully down her back", lines: [
                curve((72, 31), (82, 48), (82, 68), (72, 78), (64, 62), (65, 44)),
            ]),
            Step(hint: "Bright eyes looking right back over her shoulder", lines: [
                curve((35, 39), (39, 36.8), (43, 39)),
                curve((35, 39), (39, 41), (43, 39)),
                arc(38.5, 39, 1.6, 1.6),
                curve((48, 39.5), (52.5, 37.2), (56.5, 39.5)),
                curve((48, 39.5), (52.5, 41.5), (56.5, 39.5)),
                arc(52, 39.5, 1.6, 1.6),
                curve((34, 34.5), (39, 33), (43, 34.5)),
                curve((48, 34.8), (53, 33.2), (57, 35)),
            ]),
            Step(hint: "A soft little nose and gentle parted lips", lines: [
                curve((44, 39), (41, 46), (44.5, 47.5)),
                curve((39, 52), (43, 51), (47, 52.5)),
                curve((39.5, 52.5), (43, 55), (47, 52.8)),
            ]),
            Step(hint: "Her gleaming pearl earring and turned shoulder", lines: [
                arc(59, 54, 4.5, 4.5),
                arc(57.5, 52.5, 1.2, 1.2),
                curve((39, 58), (26, 72), (20, 92)),
                curve((54, 59), (66, 74), (74, 92)),
                curve((36, 68), (47, 74), (58, 67)),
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
