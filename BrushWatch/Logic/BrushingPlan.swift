import Foundation

/// The guided 2-minute routine: four quadrants with equal time, and inside each one
/// the outer faces, inner faces, then chewing surfaces.
struct BrushingPlan {
    enum Quadrant: Int, CaseIterable, Identifiable {
        case upperRight, upperLeft, lowerLeft, lowerRight
        var id: Int { rawValue }
        var title: String {
            switch self {
            case .upperRight: "Top right"
            case .upperLeft: "Top left"
            case .lowerLeft: "Bottom left"
            case .lowerRight: "Bottom right"
            }
        }
        var isUpper: Bool { self == .upperRight || self == .upperLeft }
        /// The child's own right, which is the left side of a mouth drawn facing them.
        var isRight: Bool { self == .upperRight || self == .lowerRight }
    }

    enum Surface: Int, CaseIterable, Identifiable {
        case outside, inside, chewing
        var id: Int { rawValue }
        var title: String {
            switch self {
            case .outside: "Outside"
            case .inside: "Inside"
            case .chewing: "Tops"
            }
        }
        var hint: String {
            switch self {
            case .outside: "Small circles on the outside"
            case .inside: "Now the inside, by your tongue"
            case .chewing: "Scrub the chewing tops"
            }
        }
    }

    struct Step: Equatable {
        let quadrant: Quadrant
        let surface: Surface
    }

    let duration: TimeInterval

    var quadrantDuration: TimeInterval { duration / Double(Quadrant.allCases.count) }

    /// The step at `elapsed` seconds, or nil once the session is over.
    func step(at elapsed: TimeInterval) -> Step? {
        guard elapsed >= 0, elapsed < duration else { return nil }
        let q = min(Int(elapsed / quadrantDuration), Quadrant.allCases.count - 1)
        let inQuadrant = elapsed - Double(q) * quadrantDuration
        let s = min(Int(inQuadrant / (quadrantDuration / Double(Surface.allCases.count))), Surface.allCases.count - 1)
        return Step(quadrant: Quadrant(rawValue: q)!, surface: Surface(rawValue: s)!)
    }

    func progress(at elapsed: TimeInterval) -> Double { min(1, max(0, elapsed / duration)) }

    /// Progress through the current quadrant, 0...1.
    func quadrantProgress(at elapsed: TimeInterval) -> Double {
        guard elapsed < duration else { return 1 }
        return elapsed.truncatingRemainder(dividingBy: quadrantDuration) / quadrantDuration
    }

    func isDone(_ quadrant: Quadrant, at elapsed: TimeInterval) -> Bool {
        elapsed >= Double(quadrant.rawValue + 1) * quadrantDuration
    }
}
