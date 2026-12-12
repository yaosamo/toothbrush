import SwiftUI

/// The pet's transform while it moves. Applied on top of its resting layout.
struct PetPose: Equatable {
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rotation: Double = 0
    var scaleX: CGFloat = 1
    var scaleY: CGFloat = 1
}

/// The handful of placeholder animations every trick is built from. Tricks name one in `Catalog.json`
/// (`"motion"`). When real sprite animations exist, a trick can point at its own frames instead.
enum PetMotion: String {
    case jump, spin, flip, shake, wiggle, squash, float, dash, grow, shrink, tilt, bounce, flop, rocket, purr
    /// Kung fu: the pet also holds a pose (`kungFu`) while these play.
    case palm, kick, flyingKick
    /// Laser Eyes: a little power-up shudder (HomeView turns laser mode on).
    case laser
    /// Piano: a little bop on every note played (HomeView brings out the keyboard).
    case piano
    /// Treasure Detector: looks left and right (HomeView turns detector mode on).
    case detector
    /// Dance: bouncy side-to-side groove with a spin.
    case dance

    /// Art Class: a happy hop (HomeView opens the drawing lessons).
    case art

    struct Step {
        var pose: PetPose
        /// 0 snaps without animating (used to reset rotation after a full turn).
        var duration: Double
    }

    /// The kung fu pose to hold while this motion plays, if any.
    var kungFu: Panda.Move? {
        switch self {
        case .palm: .palm
        case .kick, .flyingKick: .kick
        default: nil
        }
    }

    func steps(size s: CGFloat) -> [Step] {
        func st(_ d: Double, x: CGFloat = 0, y: CGFloat = 0, r: Double = 0, sx: CGFloat = 1, sy: CGFloat = 1) -> Step {
            Step(pose: PetPose(x: x, y: y, rotation: r, scaleX: sx, scaleY: sy), duration: d)
        }
        let rest = st(0.15)
        switch self {
        case .jump:
            return [st(0.1, sx: 1.15, sy: 0.85), st(0.25, y: -s * 0.5, sx: 0.9, sy: 1.1), st(0.22), st(0.08, sx: 1.15, sy: 0.85), rest]
        case .spin:
            return [st(0.6, r: 360), st(0)]
        case .flip:
            return [st(0.1, sx: 1.1, sy: 0.9), st(0.3, y: -s * 0.6, r: -180), st(0.3, r: -360), st(0)]
        case .shake:
            return (0..<4).flatMap { _ in [st(0.05, x: 12), st(0.05, x: -12)] } + [rest]
        case .wiggle:
            return (0..<3).flatMap { _ in [st(0.12, r: 15), st(0.12, r: -15)] } + [rest]
        case .squash:
            return [st(0.15, sx: 1.35, sy: 0.6), st(0.12, sx: 0.9, sy: 1.15), rest]
        case .float:
            return [st(0.6, y: -s * 0.4), st(0.6, y: -s * 0.45), st(0.5)]
        case .dash:
            return [st(0.2, x: s), st(0.35, x: -s), st(0.2)]
        case .grow:
            return [st(0.3, sx: 1.5, sy: 1.5), st(0.5, sx: 1.5, sy: 1.5), st(0.3)]
        case .shrink:
            return [st(0.3, sx: 0.3, sy: 0.3), st(0.5, sx: 0.3, sy: 0.3), st(0.3)]
        case .tilt:
            return [st(0.2, r: 20), st(0.6, r: 20), st(0.2)]
        case .bounce:
            return (0..<3).flatMap { _ in [st(0.12, y: -s * 0.2), st(0.12)] }
        case .rocket:
            // A quick round trip. The Rocket trick itself goes to space and stays (HomeView.blastOff).
            let space = -max(s * 7, 1400)
            return [st(0.25, y: s * 0.05, sx: 1.2, sy: 0.75), st(0.9, y: space, sx: 0.85, sy: 1.2),
                    st(0.8, y: space), st(0.75, y: -s * 0.1, sx: 0.9, sy: 1.15),
                    st(0.1, sx: 1.25, sy: 0.75), st(0.25)]
        case .palm:
            // Wind up, lunge into the strike, hold, step back.
            return [st(0.15, x: -s * 0.05, sx: 0.95, sy: 1.03), st(0.1, x: s * 0.12), st(0.55, x: s * 0.12), st(0.2)]
        case .kick:
            // Lean away from the kicking leg and hold it.
            return [st(0.12, r: -4), st(0.1, x: -s * 0.04, r: -10), st(0.6, x: -s * 0.04, r: -10), st(0.2)]
        case .flyingKick:
            // Crouch, leap up and across with the leg out, come back down and land.
            return [st(0.12, sx: 1.15, sy: 0.85), st(0.35, x: s * 0.3, y: -s * 0.5, r: -12),
                    st(0.3, x: s * 0.4, y: -s * 0.35, r: -12), st(0.3), st(0.08, sx: 1.15, sy: 0.85), rest]
        case .laser:
            return [st(0.12, sx: 1.06, sy: 0.94), st(0.06, x: -3), st(0.06, x: 3), st(0.06, x: -2), st(0.06, x: 2), st(0.15)]
        case .art:
            return [st(0.12, y: -s * 0.08, sx: 0.96, sy: 1.06), st(0.12)]
        case .detector:
            return [st(0.3, r: -10), st(0.35, r: 10), st(0.25)]
        case .dance:
            // Two bouncy side-to-side steps, a happy spin, and a final shimmy.
            return [
                st(0.14, x: -s * 0.1, y: -s * 0.14, r: -12, sx: 0.94, sy: 1.08),
                st(0.12, x: -s * 0.1, sx: 1.12, sy: 0.88),
                st(0.14, x: s * 0.1, y: -s * 0.14, r: 12, sx: 0.94, sy: 1.08),
                st(0.12, x: s * 0.1, sx: 1.12, sy: 0.88),
                st(0.14, x: -s * 0.1, y: -s * 0.14, r: -12, sx: 0.94, sy: 1.08),
                st(0.12, x: -s * 0.1, sx: 1.12, sy: 0.88),
                st(0.14, x: s * 0.1, y: -s * 0.14, r: 12, sx: 0.94, sy: 1.08),
                st(0.38, y: -s * 0.18, r: 360),
                st(0),
                st(0.1, sx: 1.16, sy: 0.84),
                rest,
            ]
        case .piano:
            return [st(0.07, y: s * 0.03, sx: 1.05, sy: 0.95), st(0.12)]
        case .purr:
            // A slow, happy sway.
            return [st(0.35, r: 6, sx: 1.04, sy: 0.97), st(0.35, r: -6, sx: 1.04, sy: 0.97), st(0.2)]
        case .flop:
            return [st(0.3, y: s * 0.1, r: 90), st(1.0, y: s * 0.1, r: 90), st(0.3)]
        }
    }
}

