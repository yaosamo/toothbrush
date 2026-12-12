import SwiftUI
import UIKit

/// The Art trick: pick a picture, trace it step by step with the pet as the teacher, then color it in.
/// Finished drawings are kept and shown on their tiles.
struct ArtView: View {
    let mood: PetMood
    let onClose: () -> Void

    @Environment(GameStore.self) private var store
    @State private var session: ArtSession?
    @State private var finished = false

    private static let free = "free"

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if let session {
                if finished { gallery(session) } else { lesson(session) }
            } else {
                picker
            }
        }
        .foregroundStyle(Color.ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            // The classroom wall and floor.
            VStack(spacing: 0) {
                Color(hex: "FFE7B8")
                Rectangle().fill(Color.ink).frame(height: 3)
                Color(hex: "D8A068").frame(height: 150)
            }
            .ignoresSafeArea()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("art")
    }

    private var topBar: some View {
        HStack {
            Button { if session == nil { onClose() } else { withAnimation { session = nil; finished = false } } } label: {
                Image(systemName: session == nil ? "xmark" : "chevron.left").font(.system(size: 16, weight: .black))
                    .frame(width: 40, height: 40).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(session == nil ? "art.close" : "art.back")
            Spacer()
            Text(session.map { $0.lesson?.name ?? "Free Drawing" } ?? "ART CLASS").font(.pixel(20))
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 10)
    }

    /// The pet, saying what to do.
    private func teacher(_ text: String) -> some View {
        HStack(alignment: .bottom, spacing: 10) {
            PetView(mood: .happy,
                    headgear: store.equipped(.headgear), shirt: store.equipped(.shirt),
                    bottoms: store.equipped(.bottoms), accessory: store.equipped(.accessory),
                    cheering: finished, fullness: store.fullness)
                .frame(width: 74, height: 74).allowsHitTesting(false)
            Text(text).font(.pixel(15)).multilineTextAlignment(.leading).lineLimit(3).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .padding(.horizontal, 12).padding(.vertical, 8).pixelPanel(.white)
                .accessibilityIdentifier("art.hint")
        }
        .padding(.horizontal, 18)
    }

    // MARK: Picking

    private var picker: some View {
        VStack(spacing: 12) {
            teacher("What shall we draw?")
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 16) {
                    ForEach(ArtLesson.all) { l in tile(l.id, l.name, l) }
                    tile(Self.free, "Free Draw", nil)
                }
                .padding(.horizontal, 18).padding(.vertical, 6)
            }
        }
    }

    private func tile(_ id: String, _ name: String, _ lesson: ArtLesson?) -> some View {
        Button {
            Sounds.shared.play(.pop)
            withAnimation { session = ArtSession(lesson); finished = false }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Color.white
                    if let mine = store.state.artworks[id] {
                        ArtworkView(art: mine)
                    } else if let lesson {
                        // How it will look.
                        Canvas { c, s in
                            for l in lesson.steps.flatMap(\.lines) { c.stroke(artPath(l, s.width), with: .color(.ink.opacity(0.75)), style: artStroke(2.6, s.width)) }
                        }
                    } else {
                        Image(systemName: "scribble.variable").font(.system(size: 40, weight: .bold)).foregroundStyle(Color(hex: "A65CF0"))
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .overlay(alignment: .topTrailing) {
                    if store.state.artworks[id] != nil {
                        Image(systemName: "star.fill").font(.system(size: 16)).foregroundStyle(Color(hex: "F2BD2E"))
                            .shadow(color: .ink, radius: 0, x: 1, y: 1).padding(4)
                    }
                }
                Text(name).font(.pixel(12)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(6).padding(.bottom, 2).pixelPanel()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(store.state.artworks[id] == nil ? "" : "drawn")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("art.lesson.\(id)")
    }

    // MARK: Drawing

    private func lesson(_ s: ArtSession) -> some View {
        VStack(spacing: 12) {
            teacher(s.current?.hint ?? (s.lesson == nil ? "Draw anything you like!" : "Beautiful! Now color it in."))
            if let l = s.lesson { progress(s, l) }
            ArtBoard(session: s) {
                // A step is finished.
                Sounds.shared.play(s.coloring ? .boing : .pop)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
            .padding(10)
            .background(Rectangle().fill(Color(hex: "A8683A")))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
            .padding(.horizontal, 14)
            if s.coloring { paints(s) }
            HStack(spacing: 14) {
                Button("UNDO") { s.undo(); Sounds.shared.play(.pop, volume: 0.5) }
                    .buttonStyle(PixelButtonStyle(fill: .white))
                    .opacity(s.canUndo ? 1 : 0.45).disabled(!s.canUndo)
                    .accessibilityIdentifier("art.undo")
                if s.coloring {
                    Button("ALL DONE!") { finish(s) }.buttonStyle(PixelButtonStyle())
                        .disabled(s.art.lines.isEmpty)
                        .accessibilityIdentifier("art.done")
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func progress(_ s: ArtSession, _ l: ArtLesson) -> some View {
        HStack(spacing: 5) {
            ForEach(l.steps.indices, id: \.self) { i in
                Rectangle().fill(i < s.step ? Color(hex: "5CC870") : i == s.step ? Color(hex: "FFD83C") : .white)
                    .frame(height: 10).overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            }
        }
        .padding(.horizontal, 22)
        .animation(.snappy, value: s.step)
    }

    private func paints(_ s: ArtSession) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 8) {
            ForEach(Artwork.paints.indices, id: \.self) { i in
                Button { s.paint = i; Sounds.shared.play(.pop, volume: 0.5) } label: {
                    Rectangle().fill(Color(hex: Artwork.paints[i])).frame(height: 36)
                        .overlay(Rectangle().stroke(Color.ink, lineWidth: s.paint == i ? 5 : 2))
                        .scaleEffect(s.paint == i ? 1.1 : 1)
                        .animation(.spring(duration: 0.2), value: s.paint)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("art.paint.\(i)")
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: Finished

    private func finish(_ s: ArtSession) {
        store.saveArtwork(s.art, for: s.lesson?.id ?? Self.free)
        Sounds.shared.play(.boing)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.spring(duration: 0.5)) { finished = true }
    }

    /// The drawing in a golden frame, with confetti.
    private func gallery(_ s: ArtSession) -> some View {
        VStack(spacing: 20) {
            teacher("Ta-da! You're a real artist!")
            VStack(spacing: 10) {
                ArtworkView(art: s.art).background(Color.white).aspectRatio(1, contentMode: .fit)
                    .padding(16)
                    .background(Rectangle().fill(Color(hex: "F2BD2E")))
                    .overlay(Rectangle().strokeBorder(Color(hex: "B87A14"), lineWidth: 6))
                    .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
                Text(s.lesson?.name ?? "My Drawing").font(.pixel(15))
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Rectangle().fill(Color(hex: "F0CC6A"))).overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
            }
            .padding(.horizontal, 34)
            .accessibilityElement(children: .contain).accessibilityIdentifier("art.finished")
            Button("Draw more") { withAnimation { session = nil; finished = false } }.buttonStyle(PixelButtonStyle())
                .accessibilityIdentifier("art.more")
            Spacer(minLength: 0)
        }
        .overlay { Confetti().allowsHitTesting(false) }
    }
}

private func artPath(_ p: [CGPoint], _ width: CGFloat) -> Path {
    let k = width / 100
    var path = Path()
    guard let first = p.first else { return path }
    path.move(to: CGPoint(x: first.x * k, y: first.y * k))
    // A dot still leaves a mark.
    if p.count == 1 { path.addLine(to: CGPoint(x: first.x * k + 0.1, y: first.y * k)) }
    for q in p.dropFirst() { path.addLine(to: CGPoint(x: q.x * k, y: q.y * k)) }
    return path
}

private func artStroke(_ thickness: CGFloat, _ width: CGFloat) -> StrokeStyle {
    StrokeStyle(lineWidth: thickness * width / 100, lineCap: .round, lineJoin: .round)
}

/// A drawing: the paint underneath, the pencil lines on top.
struct ArtworkView: View {
    let art: Artwork

    var body: some View {
        Canvas { c, s in
            for l in art.lines { if let i = l.paint, Artwork.paints.indices.contains(i) { c.stroke(artPath(l.path, s.width), with: .color(Color(hex: Artwork.paints[i])), style: artStroke(8, s.width)) } }
            for l in art.lines where l.paint == nil { c.stroke(artPath(l.path, s.width), with: .color(.ink), style: artStroke(2.6, s.width)) }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
    }
}

/// The sheet of paper: the drawing so far, the dotted lines to trace, and a pencil showing how.
private struct ArtBoard: View {
    let session: ArtSession
    let onStep: () -> Void
    @State private var touching = false

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack {
                Color.white
                ArtworkView(art: session.art)
                if let step = session.current {
                    Canvas { c, s in
                        for (i, line) in step.lines.enumerated() {
                            // Only what's still to be drawn: the dots go as they're drawn over.
                            for (k, p) in line.enumerated() where k % 2 == 0 && !session.covered[i][k] {
                                let z = w * 0.016, r = CGRect(x: p.x * w / 100 - z / 2, y: p.y * w / 100 - z / 2, width: z, height: z)
                                c.fill(Path(ellipseIn: r.insetBy(dx: -z * 0.9, dy: -z * 0.9)), with: .color(Color(hex: "FFD83C").opacity(0.35)))
                                c.fill(Path(ellipseIn: r), with: .color(Color(hex: "E8662A")))
                            }
                        }
                    }
                    if !touching, let line = session.nextLine { PencilHint(line: line, width: w) }
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        touching = true
                        session.draw(to: CGPoint(x: v.location.x * 100 / w, y: v.location.y * 100 / w))
                    }
                    .onEnded { _ in
                        touching = false
                        if session.lift() { onStep() }
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        .accessibilityElement()
        .accessibilityIdentifier("art.canvas")
        .accessibilityValue(Text(verbatim: session.coloring ? "color" : "step \(session.step)"))
    }
}

/// A pencil going along the next line again and again, showing where to start and which way to go.
private struct PencilHint: View {
    let line: [CGPoint]
    let width: CGFloat
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let time = max(0.9, Double(line.count) * 0.035), cycle = time + 0.7
            let t = ctx.date.timeIntervalSince(start).truncatingRemainder(dividingBy: cycle)
            let p = line[min(Int(t / time * Double(line.count)), line.count - 1)]
            Image(systemName: "pencil").font(.system(size: 34, weight: .black)).foregroundStyle(Color(hex: "3C7FD8"))
                .shadow(color: .white, radius: 2)
                // The tip is at the bottom left.
                .position(x: p.x * width / 100 + 15, y: p.y * width / 100 - 15)
                .opacity(t > time + 0.3 ? 0 : 1)
        }
        .allowsHitTesting(false)
    }
}

/// Colored squares raining down once.
private struct Confetti: View {
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let t = ctx.date.timeIntervalSince(start)
            Canvas { c, s in
                guard t < 5 else { return }
                for i in 0..<60 {
                    let a = Double((i * 73) % 101) / 101, b = Double((i * 37) % 89) / 89
                    let y = (t * (0.28 + 0.2 * b) - 0.5 * a) * Double(s.height)
                    guard y > -10 else { continue }
                    let x = a * Double(s.width) + sin(t * 3 + Double(i)) * 14
                    c.fill(Path(CGRect(x: x, y: y, width: 8, height: abs(sin(t * 5 + Double(i))) * 10 + 2)), with: .color(Color(hex: Artwork.paints[i % 10])))
                }
            }
        }
    }
}
