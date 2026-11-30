import SwiftUI
import UIKit

/// Guided brushing: a countdown, a 3D SceneKit mouth with a toothbrush
/// that moves to each quadrant and poppable germs, and which surface to do now. A haptic buzz marks each new quadrant.
/// With a connected Philips Sonicare (`followsBrush`), the clock only runs while the brush is on.
struct BrushingView: View {
    let plan: BrushingPlan
    /// Pause whenever the real brush is off, resume when it's back on.
    var followsBrush = false
    let onComplete: () -> Void

    @EnvironmentObject private var ble: BLEManager
    @Environment(\.dismiss) private var dismiss
    @State private var clock: SessionClock?
    @State private var finished = false
    @State private var zapped = 0

    var body: some View {
        TimelineView(.animation) { ctx in
            let elapsed = clock?.elapsed(at: ctx.date) ?? 0
            let step = plan.step(at: elapsed)
            VStack(spacing: 16) {
                if finished {
                    done
                } else {
                    Text(timeLeft(elapsed)).font(.pixel(52)).monospacedDigit()
                        .opacity(paused ? 0.4 : 1)
                    if followsBrush { brushStatus }
                    BrushingScene3DView(plan: plan, elapsed: elapsed) { zapped += 1 }
                        .frame(maxWidth: .infinity)
                        .frame(height: 290)
                        .clipped()
                        .pixelPanel(Color(hex: "BDE8F5"))
                        .overlay(alignment: .topLeading) {
                            Text("🦠 \(zapped) zapped").font(.pixel(14))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .pixelPanel()
                                .padding(10)
                                .accessibilityIdentifier("brushing.zapped")
                        }
                    instruction(step)
                    progressBar(plan.progress(at: elapsed))
                    Button("Stop") { dismiss() }
                        .buttonStyle(PixelButtonStyle(fill: Color(hex: "D8D8E0")))
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: "BDE8F5"))
            .foregroundStyle(Color.ink)
            .onChange(of: step) { old, new in
                if new == nil, !finished { finish() }
                else if old?.quadrant != new?.quadrant { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
                else { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if clock == nil { clock = SessionClock(running: !followsBrush || ble.brushOn, at: Date()) }
        }
        .onChange(of: ble.brushOn) { _, on in
            guard followsBrush, !finished else { return }
            if on { clock?.resume(at: Date()) } else { clock?.pause(at: Date()) }
            UIImpactFeedbackGenerator(style: on ? .medium : .soft).impactOccurred()
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var paused: Bool { followsBrush && !(clock?.isRunning ?? true) }

    /// Shows whether the real brush is driving the timer.
    private var brushStatus: some View {
        Text(paused ? "PAUSED · turn your brush on" : "🪥 Brush is on")
            .font(.pixel(15))
            .padding(.horizontal, 12).padding(.vertical, 6)
            .pixelPanel(paused ? Color(hex: "F5D88A") : Color(hex: "9AF0B0"))
            .accessibilityIdentifier("brushing.status")
    }

    private func finish() {
        finished = true
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        onComplete()
    }

    private func timeLeft(_ elapsed: TimeInterval) -> String {
        let s = max(0, Int((plan.duration - elapsed).rounded(.up)))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private func instruction(_ step: BrushingPlan.Step?) -> some View {
        VStack(spacing: 10) {
            Text(step?.quadrant.title.uppercased() ?? "").font(.pixel(26))
            Text(step?.surface.hint ?? "").font(.pixel(15)).multilineTextAlignment(.center)
            HStack(spacing: 8) {
                ForEach(BrushingPlan.Surface.allCases) { s in
                    Text(s.title).font(.pixel(13))
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .pixelPanel(s == step?.surface ? .accent : .paper)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .pixelPanel()
    }

    private func progressBar(_ p: Double) -> some View {
        GeometryReader { geo in
            Rectangle().fill(Color(hex: "5CC870")).frame(width: geo.size.width * p)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 18)
        .pixelPanel()
    }

    private var done: some View {
        VStack(spacing: 20) {
            Text("✨").font(.system(size: 80))
            Text("SPARKLY CLEAN!").font(.pixel(30))
            Text("You zapped \(zapped) germs!").font(.pixel(18))
            Text("A gift is waiting for you").font(.pixel(16))
            Button("Get my gift") { dismiss() }.buttonStyle(PixelButtonStyle())
        }
    }
}

/// Top and bottom rows of teeth, split into the four quadrants. Drawn as a mirror:
/// the child's right is on the right of the screen.
struct MouthMap: View {
    let plan: BrushingPlan
    let elapsed: TimeInterval

    var body: some View {
        VStack(spacing: 14) {
            row(upper: true)
            row(upper: false)
        }
        .padding(16)
        .pixelPanel(Color(hex: "F28A9A"))
    }

    private func row(upper: Bool) -> some View {
        HStack(spacing: 10) {
            quadrant(BrushingPlan.Quadrant.allCases.first { $0.isUpper == upper && !$0.isRight }!)
            quadrant(BrushingPlan.Quadrant.allCases.first { $0.isUpper == upper && $0.isRight }!)
        }
    }

    private func quadrant(_ q: BrushingPlan.Quadrant) -> some View {
        let active = plan.step(at: elapsed)?.quadrant == q
        let done = plan.isDone(q, at: elapsed)
        let pulse = active && Int(elapsed * 2) % 2 == 0
        return VStack(spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<4, id: \.self) { _ in
                    Rectangle()
                        .fill(done ? Color(hex: "9AF0B0") : active ? (pulse ? Color(hex: "FFF27A") : .white) : Color(hex: "F4F0E8"))
                        .frame(height: 34)
                        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
                }
            }
            Text(done ? "✓ done" : active ? "🪥 here" : q.title.lowercased()).font(.pixel(12))
        }
        .padding(6)
        .overlay(Rectangle().stroke(active ? Color.ink : .clear, lineWidth: 3))
    }
}
