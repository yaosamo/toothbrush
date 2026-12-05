import SwiftUI
import UIKit

/// Guided brushing: the 3D mouth fills the screen, with only the countdown, a progress bar and the germ count
/// on top. It waits for the Philips Sonicare to turn on ("Turn on your sonic brush" plus a live indicator),
/// and the clock only runs while the brush is on. Without a paired brush, "Start without brush" runs a timed session.
struct BrushingView: View {
    let plan: BrushingPlan
    let onComplete: () -> Void

    @EnvironmentObject private var ble: BLEManager
    @Environment(\.dismiss) private var dismiss
    /// Nil until brushing starts.
    @State private var clock: SessionClock?
    /// Started with the button rather than the brush: never pauses.
    @State private var manual = false
    @State private var finished = false
    @State private var zapped = 0
    @State private var showBrushSetup = false

    @State private var kingBeaten = false
    @State private var kingBanner = false

    var body: some View {
        TimelineView(.animation) { ctx in
            let elapsed = clock?.elapsed(at: ctx.date) ?? 0
            let step = plan.step(at: elapsed)
            ZStack {
                BrushingScene3DView(plan: plan, elapsed: elapsed, onZap: { zapped += 1 }, onKing: beatKing, waiting: clock == nil)
                    .ignoresSafeArea()

                // Not shown: describes the current stretch for UI tests and VoiceOver.
                Color.clear.frame(width: 1, height: 1)
                    .accessibilityElement()
                    .accessibilityLabel(step.map { "\($0.segment.title). \($0.segment.hint)" } ?? "")
                    .accessibilityIdentifier("brushing.step")

                VStack(spacing: 0) {
                    hud(elapsed: elapsed)
                    Spacer()
                    if !finished, clock == nil || paused { brushPrompt.transition(.move(edge: .bottom).combined(with: .opacity)) }
                }
                .padding(.horizontal, 16).padding(.bottom, 12)

                if kingBanner {
                    VStack(spacing: 4) {
                        Text("👑").font(.system(size: 40))
                        Text("KING GERM DEFEATED!").font(.pixel(22)).multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .pixelPanel()
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
                }
                // Not shown: whether King Germ is beaten, for UI tests.
                Color.clear.frame(width: 1, height: 1)
                    .accessibilityElement()
                    .accessibilityIdentifier("brushing.king")
                    .accessibilityValue(kingBeaten ? "defeated" : "alive")

                if finished { done.transition(.opacity) }
            }
            .foregroundStyle(Color.ink)
            .animation(.spring(duration: 0.35), value: clock?.isRunning)
            .onChange(of: step?.index) { _, new in
                // A buzz at each new stretch of the route.
                if new == nil, clock != nil, !finished { finish() }
                else if clock?.isRunning == true { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            Sounds.shared.switchMusic(to: .brushing)
            if ble.brushOn { start() } else { Voice.shared.say(.brushGrab) }
        }
        .onChange(of: ble.brushOn) { _, on in
            guard !finished else { return }
            if on {
                if clock == nil { start() } else { clock?.resume(at: Date()) }
            } else if !manual {
                clock?.pause(at: Date())
                Voice.shared.say(.brushGrab)
            }
            UIImpactFeedbackGenerator(style: on ? .medium : .soft).impactOccurred()
        }
        .sheet(isPresented: $showBrushSetup) { BrushSetupView().environmentObject(ble) }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            Sounds.shared.switchMusic(to: Sounds.shared.homeTrack)
        }
    }

    private var paused: Bool { !(clock?.isRunning ?? false) }

    private func start(manual: Bool = false) {
        self.manual = manual
        clock = SessionClock(running: true, at: Date())
        Voice.shared.say(.brushStart)
    }

    // MARK: Overlay

    private func hud(elapsed: TimeInterval) -> some View {
        HStack(spacing: 10) {
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.system(size: 16, weight: .black))
                    .frame(width: 40, height: 40).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("brushing.close")

            VStack(spacing: 6) {
                Text(timeLeft(elapsed)).font(.pixel(30)).monospacedDigit()
                    .accessibilityIdentifier("brushing.timer")
                progressBar(plan.progress(at: elapsed))
            }
            .padding(.horizontal, 12).padding(.vertical, 6)
            .pixelPanel()
            .opacity(clock?.isRunning == true ? 1 : 0.6)

            HStack(spacing: 6) {
                PixelIconView(icon: .germ, size: 18)
                Text("\(zapped)").font(.pixel(18)).monospacedDigit()
            }
                .frame(minWidth: 64, minHeight: 40)
                .pixelPanel()
                .accessibilityIdentifier("brushing.zapped")
        }
        .padding(.top, 4)
    }

    private func progressBar(_ p: Double) -> some View {
        GeometryReader { geo in
            Rectangle().fill(Color(hex: "5CC870")).frame(width: geo.size.width * p)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 10)
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
    }

    /// "Turn on your sonic brush" with a live brush indicator.
    private var brushPrompt: some View {
        let (dot, status): (Color, String) = {
            if ble.brushOn { return (Color(hex: "5CC870"), "Brush is on") }
            if ble.brushID == nil { return (Color(hex: "A0A0B0"), "No brush paired") }
            switch ble.link {
            case .connected: return (Color(hex: "4A8CF0"), "Brush connected")
            case .unsupported: return (Color(hex: "E84A5A"), "Brush not supported")
            default: return (Color(hex: "F2A23A"), "Looking for your brush…")
            }
        }()
        return VStack(spacing: 12) {
            Text("Turn on your sonic brush!").font(.pixel(22)).multilineTextAlignment(.center)
            // Tap to pair or check the Sonicare.
            Button { showBrushSetup = true } label: {
                HStack(spacing: 8) {
                    PulsingDot(color: dot)
                    Text(status).font(.pixel(14))
                    Image(systemName: "chevron.right").font(.system(size: 10, weight: .black))
                }
                .padding(.horizontal, 12).padding(.vertical, 6)
                .pixelPanel(.white)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("brushing.indicator")
            if clock == nil, ble.brushID == nil {
                Button("Start without brush") { start(manual: true) }
                    .buttonStyle(PixelButtonStyle(fill: Color(hex: "D8D8E0"), compact: true))
                    .accessibilityIdentifier("brushing.startManual")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .pixelPanel()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("brushing.prompt")
    }

    /// King Germ was beaten: a big banner for a moment.
    private func beatKing() {
        kingBeaten = true
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { kingBanner = true }
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            withAnimation { kingBanner = false }
        }
    }

    private func finish() {
        finished = true
        Voice.shared.say(.brushDone)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        onComplete()
    }

    private func timeLeft(_ elapsed: TimeInterval) -> String {
        let s = max(0, Int((plan.duration - elapsed).rounded(.up)))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private var done: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                PixelIconView(icon: .sparkle, size: 64)
                Text("SPARKLY CLEAN!").font(.pixel(28))
                HStack(spacing: 8) {
                    PixelIconView(icon: .germ, size: 18)
                    Text("\(zapped) zapped").font(.pixel(18))
                }
                Button("Get my gift") { dismiss() }.buttonStyle(PixelButtonStyle())
            }
            .padding(24)
            .pixelPanel()
            .padding(24)
        }
    }
}

/// A status light that breathes while it's waiting.
struct PulsingDot: View {
    let color: Color
    @State private var on = false
    var body: some View {
        Rectangle().fill(color)
            .frame(width: 12, height: 12)
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            .opacity(on ? 1 : 0.35)
            .animation(.easeInOut(duration: 0.7).repeatForever(), value: on)
            .onAppear { on = true }
    }
}
