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
        ArtLesson(id: "star", name: "Shooting Star", level: .beginner, steps: [
            Step(hint: "Draw a big five-pointed star", lines: [line((58, 14), (64, 34), (85, 34), (68, 46), (74, 66), (58, 54), (42, 66), (48, 46), (31, 34), (52, 34), (58, 14))]),
            Step(hint: "Cute eyes and a happy little smile", lines: [arc(52, 40, 2.5, 2.5), arc(64, 40, 2.5, 2.5), curve((53, 47), (58, 51), (63, 47))]),
            Step(hint: "Long sweeping comet trails behind it", lines: [curve((36, 56), (22, 68), (10, 82)), curve((44, 64), (30, 76), (18, 90)), curve((30, 46), (18, 56), (8, 68))]),
            Step(hint: "Tiny twinkling stars around it", lines: [line((18, 22), (26, 22)), line((22, 18), (22, 26)), line((80, 74), (88, 74)), line((84, 70), (84, 78))]),
        ]),
        ArtLesson(id: "ice_cream", name: "Ice Cream", level: .beginner, steps: [
            Step(hint: "A big upside-down triangle cone", lines: [line((30, 48), (70, 48), (50, 92), (30, 48))]),
            Step(hint: "Criss-cross waffle lines on the cone", lines: [line((36, 60), (60, 60)), line((42, 74), (58, 74)), line((40, 48), (54, 82)), line((60, 48), (46, 82))]),
            Step(hint: "A big fluffy scoop of ice cream on top", lines: [curve((28, 48), (24, 30), (38, 18), (50, 16), (62, 18), (76, 30), (72, 48)), curve((28, 48), (36, 53), (44, 48), (50, 53), (56, 48), (64, 53), (72, 48))]),
            Step(hint: "A cherry on top and little sprinkles", lines: [arc(50, 11, 5, 5), curve((52, 7), (56, 4), (60, 5)), line((38, 30), (42, 28)), line((56, 26), (60, 29)), line((46, 38), (51, 38))]),
        ]),
        ArtLesson(id: "boat", name: "Sailboat", level: .beginner, steps: [
            Step(hint: "The curved hull of the boat", lines: [line((16, 64), (84, 64)), curve((16, 64), (24, 80), (50, 82), (76, 80), (84, 64))]),
            Step(hint: "A tall mast right in the middle", lines: [line((50, 64), (50, 14))]),
            Step(hint: "A big triangle sail catching the wind", lines: [line((50, 16), (82, 58), (50, 58))]),
            Step(hint: "A smaller front sail and wavy water", lines: [line((48, 24), (22, 58), (48, 58)), curve((8, 86), (22, 80), (36, 86), (50, 80), (64, 86), (78, 80), (92, 86))]),
        ]),
        ArtLesson(id: "cupcake", name: "Cupcake", level: .beginner, steps: [
            Step(hint: "The paper cup wrapper at the bottom", lines: [line((26, 56), (32, 90), (68, 90), (74, 56), (26, 56))]),
            Step(hint: "Vertical pleats on the wrapper", lines: [line((38, 56), (41, 90)), line((50, 56), (50, 90)), line((62, 56), (59, 90))]),
            Step(hint: "A big fluffy swirl of frosting", lines: [curve((24, 56), (22, 42), (34, 36), (30, 26), (44, 22), (50, 14), (56, 22), (70, 26), (66, 36), (78, 42), (76, 56))]),
            Step(hint: "A sweet cherry on top and sprinkles", lines: [arc(50, 12, 5, 5), line((38, 44), (43, 42)), line((56, 42), (61, 45)), line((46, 32), (51, 30))]),
        ]),
        ArtLesson(id: "cloud", name: "Rainbow Cloud", level: .beginner, steps: [
            Step(hint: "A big fluffy cloud along the bottom", lines: [curve((18, 82), (10, 74), (16, 60), (30, 56), (42, 46), (58, 46), (70, 56), (84, 60), (90, 74), (82, 82), (18, 82))]),
            Step(hint: "Three bright rainbow arches rising up", lines: [arc(50, 54, 34, 34, 195, 345), arc(50, 54, 26, 26, 195, 345), arc(50, 54, 18, 18, 195, 345)]),
            Step(hint: "Cute sleepy eyes and a cozy smile", lines: [curve((36, 68), (40, 64), (44, 68)), curve((56, 68), (60, 64), (64, 68)), curve((45, 73), (50, 77), (55, 73))]),
            Step(hint: "Little rosy cheeks on both sides", lines: [arc(32, 73, 3.5, 2.5), arc(68, 73, 3.5, 2.5)]),
        ]),
        ArtLesson(id: "mushroom", name: "Toadstool", level: .beginner, steps: [
            Step(hint: "A chunky curved stem at the bottom", lines: [curve((38, 52), (35, 72), (36, 90), (64, 90), (65, 72), (62, 52))]),
            Step(hint: "A big round dome cap on top", lines: [curve((14, 52), (18, 22), (50, 14), (82, 22), (86, 52)), curve((14, 52), (50, 58), (86, 52))]),
            Step(hint: "Big round polka dots on the cap", lines: [arc(34, 34, 6, 6), arc(56, 26, 5.5, 5.5), arc(70, 40, 5, 5), arc(48, 44, 4.5, 4.5)]),
            Step(hint: "Little tufts of grass at the base", lines: [curve((24, 90), (26, 80), (30, 90)), curve((70, 90), (74, 80), (78, 90))]),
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
        ArtLesson(id: "dino", name: "Little Dino", level: .artist, steps: [
            Step(hint: "A friendly head and long curving neck", lines: [curve((22, 22), (34, 14), (44, 24), (44, 44), (48, 54)), curve((22, 22), (16, 30), (24, 36), (34, 34), (34, 54))]),
            Step(hint: "A round belly and curving tail", lines: [curve((48, 54), (66, 54), (78, 66), (92, 62), (82, 76), (64, 78), (36, 78), (34, 54))]),
            Step(hint: "Two sturdy legs with little toes", lines: [line((38, 76), (38, 92), (48, 92), (48, 78)), line((60, 76), (60, 92), (70, 92), (70, 76))]),
            Step(hint: "Cute triangle plates down its back", lines: [line((44, 32), (50, 28), (46, 40)), line((48, 46), (56, 42), (54, 54)), line((60, 54), (68, 48), (68, 58))]),
            Step(hint: "An eye, smile, and tummy spots", lines: [arc(28, 24, 2.5, 2.5), curve((18, 31), (24, 33), (28, 31)), arc(52, 66, 4, 4), arc(64, 68, 3, 3)]),
        ]),
        ArtLesson(id: "owl", name: "Wise Owl", level: .artist, steps: [
            Step(hint: "A plump round owl body", lines: [arc(50, 52, 26, 32)]),
            Step(hint: "Two feathery ear tufts on top", lines: [line((30, 28), (26, 12), (40, 22)), line((70, 28), (74, 12), (60, 22))]),
            Step(hint: "Two huge round owl eyes and a beak", lines: [arc(39, 40, 9, 9), arc(61, 40, 9, 9), arc(39, 40, 3.5, 3.5), arc(61, 40, 3.5, 3.5), line((46, 48), (54, 48), (50, 55), (46, 48))]),
            Step(hint: "Folded wings tucked on both sides", lines: [curve((25, 46), (18, 62), (26, 76), (34, 64)), curve((75, 46), (82, 62), (74, 76), (66, 64))]),
            Step(hint: "Feathers on its belly and a branch underneath", lines: [curve((40, 62), (44, 66), (48, 62)), curve((52, 62), (56, 66), (60, 62)), curve((46, 70), (50, 74), (54, 70)), line((10, 86), (90, 86))]),
        ]),
        ArtLesson(id: "whale", name: "Happy Whale", level: .artist, steps: [
            Step(hint: "A big friendly curved whale body", lines: [curve((12, 58), (14, 34), (42, 26), (66, 38), (74, 56), (62, 72), (28, 74), (12, 58))]),
            Step(hint: "A sweeping tail fluke at the back", lines: [curve((72, 54), (86, 42), (92, 48), (82, 58), (92, 68), (82, 72), (70, 60))]),
            Step(hint: "Belly stripes and a little flipper", lines: [curve((14, 62), (34, 62), (52, 68)), curve((44, 64), (48, 78), (56, 74), (52, 64))]),
            Step(hint: "A cheerful eye and big smile", lines: [arc(26, 50, 3, 3), curve((14, 58), (24, 62), (34, 58))]),
            Step(hint: "A splashy water spout from the top!", lines: [curve((36, 28), (34, 14), (24, 10)), curve((38, 28), (40, 14), (50, 10)), curve((8, 86), (28, 80), (50, 86), (72, 80), (92, 86))]),
        ]),
        ArtLesson(id: "car", name: "Retro Car", level: .artist, steps: [
            Step(hint: "The lower car body and bumpers", lines: [curve((12, 68), (12, 54), (26, 50), (76, 50), (88, 56), (88, 68), (12, 68))]),
            Step(hint: "The rounded roof and windows", lines: [curve((26, 50), (34, 30), (64, 30), (74, 50)), line((50, 30), (50, 50))]),
            Step(hint: "Two big wheels with hubcaps", lines: [arc(28, 70, 11, 11), arc(28, 70, 5, 5), arc(72, 70, 11, 11), arc(72, 70, 5, 5)]),
            Step(hint: "Headlight, door handle, and road line", lines: [arc(84, 58, 3, 3), line((54, 56), (60, 56)), line((6, 82), (94, 82))]),
            Step(hint: "Zooming speed lines behind it!", lines: [line((6, 40), (18, 40)), line((4, 48), (14, 48))]),
        ]),
        ArtLesson(id: "castle", name: "Castle", level: .artist, steps: [
            Step(hint: "The wide stone castle wall", lines: [line((26, 48), (26, 90), (74, 90), (74, 48), (26, 48))]),
            Step(hint: "Two tall side towers with pointy roofs", lines: [line((12, 38), (12, 90), (26, 90), (26, 38)), line((10, 38), (19, 18), (28, 38), (10, 38)), line((74, 38), (74, 90), (88, 90), (88, 38)), line((72, 38), (81, 18), (90, 38), (72, 38))]),
            Step(hint: "A tall center tower and waving flag", lines: [line((40, 28), (40, 48)), line((60, 28), (60, 48)), line((38, 28), (50, 10), (62, 28), (38, 28)), line((50, 10), (50, 4)), line((50, 4), (62, 7), (50, 10))]),
            Step(hint: "An arched wooden gate in the middle", lines: [curve((40, 90), (40, 68), (50, 62), (60, 68), (60, 90)), line((50, 62), (50, 90))]),
            Step(hint: "Little castle windows and battlements", lines: [arc(19, 54, 3, 4), arc(81, 54, 3, 4), arc(50, 38, 3, 4)]),
        ]),
        ArtLesson(id: "unicorn", name: "Unicorn", level: .artist, steps: [
            Step(hint: "A graceful curving neck and snout", lines: [curve((44, 90), (44, 62), (32, 54), (18, 52), (14, 42), (28, 32), (44, 24), (62, 36), (64, 66), (68, 90))]),
            Step(hint: "A tall magical spiral horn!", lines: [line((30, 30), (14, 8), (38, 26)), line((22, 18), (28, 22)), line((26, 23), (33, 26))]),
            Step(hint: "A cute ear and flowing wavy mane", lines: [line((42, 24), (46, 12), (52, 24)), curve((52, 24), (68, 26), (76, 42), (70, 58), (80, 72), (68, 84))]),
            Step(hint: "A bright eye, eyelashes, and little nostril", lines: [arc(32, 38, 3.5, 3.5), line((30, 33), (28, 30)), line((34, 33), (36, 30)), arc(20, 45, 1.5, 1.5)]),
            Step(hint: "Magical sparkles floating around!", lines: [line((78, 16), (86, 16)), line((82, 12), (82, 20)), line((10, 68), (18, 68)), line((14, 64), (14, 72))]),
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
        ArtLesson(id: "scream", name: "The Scream", level: .master, steps: [
            Step(hint: "The steep bridge railing slicing across", lines: [line((6, 34), (92, 92)), line((6, 46), (76, 94)), line((6, 58), (58, 94))]),
            Step(hint: "Swirling fiery sunset waves in the sky", lines: [curve((6, 14), (30, 8), (58, 18), (94, 10)), curve((6, 26), (34, 18), (62, 28), (94, 22)), curve((48, 36), (70, 30), (94, 38))]),
            Step(hint: "The wavy figure standing on the bridge", lines: [curve((36, 92), (38, 72), (42, 58)), curve((64, 92), (62, 72), (58, 58))]),
            Step(hint: "Hands pressed up against its cheeks", lines: [curve((42, 58), (36, 46), (40, 34), (44, 44)), curve((58, 58), (64, 46), (60, 34), (56, 44))]),
            Step(hint: "The long oval head of the figure", lines: [curve((41, 34), (43, 24), (50, 22), (57, 24), (59, 34), (55, 48), (50, 51), (45, 48), (41, 34))]),
            Step(hint: "Zoom in! Wide surprised eyes and a big O mouth", lines: [arc(46, 32, 2.5, 3.5), arc(54, 32, 2.5, 3.5), arc(50, 43, 3, 5)]),
        ]),
        ArtLesson(id: "persistence", name: "Melting Clock", level: .master, steps: [
            Step(hint: "The solid rectangular table edge", lines: [line((8, 52), (66, 52), (84, 64), (84, 92)), line((8, 52), (8, 92)), line((66, 52), (66, 92))]),
            Step(hint: "The soft melting clock draped over the corner", lines: [curve((24, 52), (32, 36), (54, 34), (68, 46), (72, 66), (66, 82), (50, 84), (42, 68), (44, 54), (24, 52))]),
            Step(hint: "The inner rim of the melting clock", lines: [curve((32, 50), (38, 40), (54, 39), (63, 48), (66, 65), (61, 76), (51, 77), (47, 66), (48, 54))]),
            Step(hint: "Zoom in! Clock ticks and bent melting hands", lines: [line((48, 43), (48, 46)), line((58, 50), (56, 52)), line((60, 64), (57, 64)), line((54, 73), (54, 70)), curve((52, 58), (50, 48)), curve((52, 58), (58, 64))]),
            Step(hint: "Distant sea horizon and rocky cliffs", lines: [line((6, 34), (34, 34)), line((66, 34), (94, 34)), curve((66, 34), (76, 22), (86, 20), (94, 28))]),
            Step(hint: "A bare twisted branch rising from the table", lines: [curve((22, 52), (20, 30), (14, 16)), curve((20, 34), (32, 22), (40, 18))]),
        ]),
        ArtLesson(id: "frida", name: "Frida Portrait", level: .master, steps: [
            Step(hint: "A soft egg-shaped face and graceful neck", lines: [curve((35, 34), (35, 46), (41, 56), (50, 60), (59, 56), (65, 46), (65, 34)), line((43, 58), (42, 68)), line((57, 58), (58, 68))]),
            Step(hint: "Braided hair framing her face", lines: [curve((50, 24), (36, 26), (32, 40), (35, 54)), curve((50, 24), (64, 26), (68, 40), (65, 54)), curve((30, 28), (50, 18), (70, 28))]),
            Step(hint: "Three big blooming flowers in her hair crown", lines: [arc(34, 20, 7, 7), arc(50, 14, 8, 8), arc(66, 20, 7, 7), arc(34, 20, 2.5, 2.5), arc(50, 14, 3, 3), arc(66, 20, 2.5, 2.5)]),
            Step(hint: "Zoom in! Her iconic bold brows and expressive eyes", lines: [curve((37, 36), (44, 34), (50, 37), (56, 34), (63, 36)), curve((38, 41), (42, 39), (46, 41)), curve((38, 41), (42, 43), (46, 41)), arc(42, 41, 1.6, 1.6), curve((54, 41), (58, 39), (62, 41)), curve((54, 41), (58, 43), (62, 41)), arc(58, 41, 1.6, 1.6)]),
            Step(hint: "Zoom in! Delicate nose and full confident lips", lines: [curve((50, 40), (49, 47), (52, 48)), curve((44, 52), (47, 51), (50, 52), (53, 51), (56, 52)), curve((44, 52.5), (50, 55.5), (56, 52.5))]),
            Step(hint: "Dangling earrings, embroidered blouse, and jungle leaves", lines: [arc(32, 54, 3, 4), arc(68, 54, 3, 4), curve((24, 92), (28, 72), (42, 68), (50, 74), (58, 68), (72, 72), (76, 92)), curve((8, 44), (18, 34), (26, 44), (16, 52), (8, 44)), curve((92, 44), (82, 34), (74, 44), (84, 52), (92, 44))]),
        ]),
        ArtLesson(id: "eiffel", name: "Eiffel Tower", level: .master, steps: [
            Step(hint: "The sweeping curved left and right outer legs", lines: [curve((50, 8), (48, 38), (40, 66), (22, 92)), curve((50, 8), (52, 38), (60, 66), (78, 92))]),
            Step(hint: "The grand arch and inner legs", lines: [curve((34, 92), (40, 76), (50, 72), (60, 76), (66, 92)), line((22, 92), (34, 92)), line((66, 92), (78, 92))]),
            Step(hint: "The first and second observation decks", lines: [line((32, 68), (68, 68)), line((34, 64), (66, 64)), line((40, 46), (60, 46)), line((41, 42), (59, 42))]),
            Step(hint: "The top deck and radio spire", lines: [line((46, 20), (54, 20)), line((50, 8), (50, 4))]),
            Step(hint: "Zoom in! Criss-cross iron lattice beams", lines: [line((36, 64), (58, 46)), line((64, 64), (42, 46)), line((43, 42), (54, 22)), line((57, 42), (46, 22))]),
            Step(hint: "Fluffy Parisian clouds drifting behind", lines: [curve((8, 30), (14, 22), (24, 24), (28, 30), (8, 30)), curve((72, 26), (78, 18), (88, 20), (92, 26), (72, 26))]),
        ]),
        ArtLesson(id: "dragon", name: "Dragon", level: .master, steps: [
            Step(hint: "The fierce snout and horned dragon head", lines: [curve((22, 38), (34, 26), (52, 24), (60, 34), (46, 44), (24, 46), (22, 38)), line((48, 24), (62, 10), (56, 28)), line((40, 26), (48, 14), (46, 26))]),
            Step(hint: "The lower jaw roaring open with sharp teeth", lines: [curve((26, 48), (40, 56), (54, 48)), line((28, 46), (30, 50), (33, 46)), line((36, 46), (38, 50), (41, 46))]),
            Step(hint: "Zoom in! Fierce eye, brow ridge, and smoking nostril", lines: [curve((38, 32), (44, 30), (48, 34)), arc(43, 35, 2.5, 2.5), arc(27, 39, 1.5, 1.5)]),
            Step(hint: "A strong scaly S-curved neck", lines: [curve((56, 38), (64, 56), (56, 76), (62, 92)), curve((44, 54), (48, 70), (40, 86), (44, 92))]),
            Step(hint: "Wide bat-like wings with ribbed bones", lines: [curve((60, 48), (82, 24), (94, 36), (84, 56), (90, 70), (74, 72), (60, 64)), line((60, 52), (86, 38)), line((60, 56), (82, 58))]),
            Step(hint: "Blazing dragon fire breathing out!", lines: [curve((22, 46), (12, 42), (6, 50), (14, 54), (8, 62), (20, 58), (28, 52))]),
        ]),
        ArtLesson(id: "violin", name: "Violin", level: .master, steps: [
            Step(hint: "The graceful upper and lower bouts of the body", lines: [curve((44, 38), (32, 40), (32, 54), (38, 60), (28, 70), (30, 86), (50, 92), (70, 86), (72, 70), (62, 60), (68, 54), (68, 40), (56, 38))]),
            Step(hint: "The long neck, fingerboard, and curled scroll", lines: [line((46, 38), (46, 16)), line((54, 38), (54, 16)), arc(50, 11, 5, 5), line((46, 38), (45, 62), (55, 62), (54, 38))]),
            Step(hint: "Zoom in! Classic curved f-holes and bridge", lines: [curve((38, 66), (41, 72), (38, 78)), curve((62, 66), (59, 72), (62, 78)), line((43, 72), (57, 72))]),
            Step(hint: "The tailpiece, chin rest, and four taut strings", lines: [line((46, 88), (44, 78), (56, 78), (54, 88)), arc(37, 84, 6, 4), line((48, 16), (48, 78)), line((52, 16), (52, 78))]),
            Step(hint: "The wooden bow resting diagonally across", lines: [line((12, 72), (88, 36)), line((14, 76), (88, 40))]),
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
