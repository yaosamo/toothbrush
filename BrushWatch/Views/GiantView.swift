import SwiftUI
import UIKit

/// The end of a rainbow tummy: the pet is so big it stands on the Earth, seen from space. The view pulls back from
/// its face until the whole planet shows; tap it to make it jump (the Earth shakes). Then it shrinks back home.
struct GiantView: View {
    let mood: PetMood
    let onDone: () -> Void

    @Environment(GameStore.self) private var store
    /// How far the view has pulled back: 0 right up close, 1 the whole planet.
    @State private var out = false
    @State private var ready = false
    @State private var jumping = false
    @State private var shake = false
    @State private var shrinking = false

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height, r = w * 0.46
            let top = h * 0.6, pet = w * 0.56
            ZStack {
                SpaceSky()
                ZStack {
                    PixelIconView(icon: .moon, size: 46).position(x: w * 0.86, y: h * 0.2)
                    SpaceJunk(width: w, height: h)
                    Globe().frame(width: r * 2, height: r * 2)
                        .position(x: w / 2, y: top + r - 10)
                        .offset(x: shake ? 5 : 0)
                    PetView(mood: mood,
                            headgear: store.equipped(.headgear), shirt: store.equipped(.shirt),
                            bottoms: store.equipped(.bottoms), accessory: store.equipped(.accessory),
                            airborne: jumping, cheering: jumping, fullness: 1)
                        .frame(width: pet, height: pet)
                        .contentShape(Rectangle())
                        .onTapGesture(perform: jump)
                        .scaleEffect(shrinking ? 0.02 : 1, anchor: .bottom)
                        .offset(y: jumping ? -46 : 0)
                        .position(x: w / 2, y: top - pet / 2 + 6)
                        .accessibilityElement()
                        .accessibilityIdentifier("giant")
                        .accessibilityAddTraits(.isButton)
                    // Clouds drift around its ankles.
                    TimelineView(.animation(minimumInterval: 1 / 20)) { ctx in
                        let t = ctx.date.timeIntervalSinceReferenceDate
                        ForEach(0..<4, id: \.self) { i in
                            Cloud().frame(width: 54 - CGFloat(i % 2) * 14)
                                .position(x: w * (0.24 + 0.175 * CGFloat(i)) + CGFloat(sin(t * 0.5 + Double(i) * 1.8)) * 14,
                                          y: top + 8 + abs(CGFloat(i) - 1.5) * 15)
                        }
                    }
                    .allowsHitTesting(false)
                }
                .scaleEffect(out ? 1 : 4.5, anchor: UnitPoint(x: 0.5, y: (top - pet * 0.6) / h))
                // On the way home it dives back down to the planet.
                .scaleEffect(shrinking ? 5 : 1, anchor: UnitPoint(x: 0.5, y: top / h))

                VStack {
                    Text("Hello, Earth! You can see me from SPACE!").font(.pixel(17)).multilineTextAlignment(.center)
                        .padding(12).pixelPanel()
                        .padding(.horizontal, 30).padding(.top, h * 0.1)
                        .accessibilityIdentifier("giant.hello")
                    Spacer()
                    Button("Make me small", action: shrink).buttonStyle(PixelButtonStyle())
                        .accessibilityIdentifier("giant.shrink")
                        .padding(.bottom, 40)
                }
                .opacity(ready && !shrinking ? 1 : 0)
                .allowsHitTesting(ready && !shrinking)
            }
        }
        .ignoresSafeArea()
        .foregroundStyle(Color.ink)
        .task {
            try? await Task.sleep(for: .seconds(0.5))
            Sounds.shared.play(.whoosh)
            withAnimation(.easeInOut(duration: 2.6)) { out = true }
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            jump()
            withAnimation(.spring(duration: 0.4)) { ready = true }
            // Goes home by itself if nobody presses the button.
            try? await Task.sleep(for: .seconds(30))
            if !Task.isCancelled { shrink() }
        }
    }

    private func jump() {
        guard !jumping, !shrinking else { return }
        Sounds.shared.play(.boing)
        withAnimation(.easeOut(duration: 0.28)) { jumping = true }
        Task {
            try? await Task.sleep(for: .seconds(0.3))
            withAnimation(.easeIn(duration: 0.22)) { jumping = false }
            try? await Task.sleep(for: .seconds(0.22))
            // Thump.
            Sounds.shared.play(.boom, volume: 0.5)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            shake = true
            withAnimation(.spring(response: 0.12, dampingFraction: 0.18)) { shake = false }
        }
    }

    private func shrink() {
        guard !shrinking else { return }
        Sounds.shared.play(.whoosh)
        withAnimation(.easeIn(duration: 1.3)) { shrinking = true }
        Task {
            try? await Task.sleep(for: .seconds(1.3))
            onDone()
        }
    }

    /// A still night sky, so pulling back feels like moving.
    private struct SpaceSky: View {
        var body: some View {
            Canvas { c, s in
                c.fill(Path(CGRect(origin: .zero, size: s)), with: .linearGradient(
                    Gradient(colors: [Color(hex: "070718"), Color(hex: "1A1446"), Color(hex: "2A1E5C")]), startPoint: .zero, endPoint: CGPoint(x: 0, y: s.height)))
                for star in SpaceBackground.stars {
                    c.fill(Path(CGRect(x: (star.x * s.width).rounded(), y: (star.y / 0.85 * s.height).rounded(), width: star.size, height: star.size)), with: .color(.white.opacity(0.9)))
                }
            }
        }
    }

    /// The whole Earth in big pixels.
    private struct Globe: View {
        private static let land: [(x: Double, y: Double, rx: Double, ry: Double)] = [
            (-0.5, -0.42, 0.34, 0.26), (-0.32, 0.22, 0.2, 0.34), (0.3, -0.5, 0.36, 0.2), (0.36, 0.02, 0.24, 0.36), (0.72, 0.4, 0.16, 0.12), (0.02, 0.9, 0.5, 0.1),
        ]
        var body: some View {
            Canvas { c, s in
                let n = 44, px = s.width / CGFloat(n)
                for j in 0..<n {
                    for i in 0..<n {
                        let x = (Double(i) + 0.5) / Double(n) * 2 - 1, y = (Double(j) + 0.5) / Double(n) * 2 - 1
                        let d = (x * x + y * y).squareRoot()
                        guard d < 1 else { continue }
                        let wobble = sin(x * 17 + y * 5) * 0.12 + sin(y * 21) * 0.1
                        let green = Self.land.contains { pow((x - $0.x) / $0.rx, 2) + pow((y - $0.y) / $0.ry, 2) < 1 + wobble }
                        let ice = y < -0.9 || y > 0.9
                        let shade = x * 0.6 + y * 0.6 > 0.45
                        let hex = d > 0.95 ? "1B1B2A" : ice ? (shade ? "C8DCF0" : "FFFFFF") : green ? (shade ? "3C9A52" : "5CC870") : (shade ? "2C62B4" : "3C7FD8")
                        c.fill(Path(CGRect(x: CGFloat(i) * px, y: CGFloat(j) * px, width: px + 0.5, height: px + 0.5)), with: .color(Color(hex: hex)))
                    }
                }
            }
            .background(Circle().fill(Color(hex: "9FD4FF").opacity(0.35)).padding(-10))
        }
    }

    private struct Cloud: View {
        var body: some View {
            PixelSprite(rows: ["....WWW.....", "..WWWWWWWW..", "WWWWWWWWWWWW", ".wwwwwwwwww."], palette: ["W": .white, "w": Color(hex: "C8DCF0")])
        }
    }
}
