import Foundation

/// The guided 2-minute routine: one continuous path around the mouth.
///
/// Positions are along an arch, as seen on screen facing the child: `u` = -1 is the back molar on the
/// screen's left (the child's right), 0 the front center, +1 the back molar on the screen's right.
/// Upper teeth: outside left → tops left → inside across → tops right → outside right;
/// then the lower teeth the same way back. Every tooth surface is brushed exactly once.
struct BrushingPlan {
    enum Arch: Equatable {
        case upper, lower
        var title: String { self == .upper ? "Top teeth" : "Bottom teeth" }
    }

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
    }

    struct Segment: Equatable {
        let arch: Arch
        let surface: Surface
        let from: Double
        let to: Double
        /// Relative time: inside passes cover both sides, so they get double.
        let weight: Double

        /// Where along the arch this segment brushes, as a closed range.
        var range: ClosedRange<Double> { min(from, to)...max(from, to) }

        var title: String { "\(arch.title) · \(surface.title)" }

        /// Kid-facing instruction. "Your right" is the screen's left.
        var hint: String {
            func place(_ u: Double) -> String { u == 0 ? "the middle" : (u < 0 ? "the back on your right" : "the back on your left") }
            if surface == .inside { return from < to ? "Inside, from your right to your left" : "Inside, from your left to your right" }
            return "\(surface == .outside ? "Outside" : "Chewing tops"): \(place(from)) → \(place(to))"
        }
    }

    static let route: [Segment] = [
        Segment(arch: .upper, surface: .outside, from: -1, to: 0, weight: 1),
        Segment(arch: .upper, surface: .chewing, from: 0, to: -1, weight: 1),
        Segment(arch: .upper, surface: .inside, from: -1, to: 1, weight: 2),
        Segment(arch: .upper, surface: .chewing, from: 1, to: 0, weight: 1),
        Segment(arch: .upper, surface: .outside, from: 0, to: 1, weight: 1),
        Segment(arch: .lower, surface: .outside, from: 1, to: 0, weight: 1),
        Segment(arch: .lower, surface: .chewing, from: 0, to: 1, weight: 1),
        Segment(arch: .lower, surface: .inside, from: 1, to: -1, weight: 2),
        Segment(arch: .lower, surface: .chewing, from: -1, to: 0, weight: 1),
        Segment(arch: .lower, surface: .outside, from: 0, to: -1, weight: 1),
    ]

    struct Step: Equatable {
        let index: Int
        let segment: Segment
        /// 0...1 through this segment.
        let progress: Double
        /// Where the brush is along the arch (-1...1).
        var position: Double { segment.from + (segment.to - segment.from) * progress }
    }

    let duration: TimeInterval
    var route: [Segment] = BrushingPlan.route

    init(duration: TimeInterval, route: [Segment] = BrushingPlan.route) {
        self.duration = duration
        self.route = route
    }

    private var unit: TimeInterval { duration / route.reduce(0) { $0 + $1.weight } }

    /// When each segment starts.
    var starts: [TimeInterval] {
        var t = 0.0
        return route.map { s in defer { t += s.weight * unit }; return t }
    }

    /// The step at `elapsed` seconds, or nil once the session is over.
    func step(at elapsed: TimeInterval) -> Step? {
        guard elapsed >= 0, elapsed < duration else { return nil }
        let starts = starts
        let i = starts.lastIndex { $0 <= elapsed } ?? 0
        let length = route[i].weight * unit
        return Step(index: i, segment: route[i], progress: min(1, (elapsed - starts[i]) / length))
    }

    func progress(at elapsed: TimeInterval) -> Double { min(1, max(0, elapsed / duration)) }

    /// Has the brush already been over this spot (arch, surface, position on the arch)?
    func isBrushed(_ arch: Arch, _ surface: Surface, at u: Double, elapsed: TimeInterval, tolerance: Double = 0.04) -> Bool {
        if elapsed >= duration { return true }
        guard let now = step(at: elapsed) else { return false }
        for (i, seg) in route.enumerated() where seg.arch == arch && seg.surface == surface {
            let covers = (seg.range.lowerBound - tolerance)...(seg.range.upperBound + tolerance)
            guard covers.contains(u) else { continue }
            if i < now.index { return true }
            if i == now.index {
                let p = now.position
                if seg.to > seg.from ? p >= u - tolerance : p <= u + tolerance { return true }
            }
        }
        return false
    }
}
