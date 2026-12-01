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

    struct Step {
        var pose: PetPose
        /// 0 snaps without animating (used to reset rotation after a full turn).
        var duration: Double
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
            // Crouch, blast off the top of the screen, hang in space, fall back and land.
            let space = -max(s * 7, 1400)
            return [st(0.25, y: s * 0.05, sx: 1.2, sy: 0.75), st(0.9, y: space, sx: 0.85, sy: 1.2),
                    st(0.8, y: space), st(0.75, y: -s * 0.1, sx: 0.9, sy: 1.15),
                    st(0.1, sx: 1.25, sy: 0.75), st(0.25)]
        case .purr:
            // A slow, happy sway.
            return [st(0.35, r: 6, sx: 1.04, sy: 0.97), st(0.35, r: -6, sx: 1.04, sy: 0.97), st(0.2)]
        case .flop:
            return [st(0.3, y: s * 0.1, r: 90), st(1.0, y: s * 0.1, r: 90), st(0.3)]
        }
    }
}

/// An emoji that pops out of the pet and drifts up while fading.
struct EffectBurst: View {
    let glyph: String
    @State private var go = false

    var body: some View {
        Text(glyph)
            .font(.system(size: 54))
            .scaleEffect(go ? 1.3 : 0.4)
            .offset(y: go ? -90 : 0)
            .opacity(go ? 0 : 1)
            .onAppear { withAnimation(.easeOut(duration: 1.3)) { go = true } }
            .allowsHitTesting(false)
    }
}
