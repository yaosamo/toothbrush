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
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(ArtLesson.Level.allCases, id: \.rawValue) { level in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                HStack(spacing: 2) {
                                    ForEach(0..<level.rawValue, id: \.self) { _ in
                                        Image(systemName: "star.fill").font(.system(size: 11))
                                    }
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Rectangle().fill(Color(hex: level.colorHex)))
                                .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
                                Text(level.title).font(.pixel(14))
                                Text("· \(level.subtitle)").font(.pixel(11)).opacity(0.65).lineLimit(1)
                            }
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                                ForEach(ArtLesson.lessons(in: level)) { l in tile(l.id, l.name, l) }
                                if level == .beginner {
                                    tile(Self.free, "Free Draw", nil)
                                }
                            }
                        }
                    }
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
            if s.lesson == nil { tools(s) }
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

    /// Free drawing's two tools: which brush, and how thick. Each shows what it draws, in the chosen color.
    private func tools(_ s: ArtSession) -> some View {
        HStack(alignment: .top, spacing: 14) {
            toolBox("BRUSH") {
                ForEach(Artwork.Brush.allCases, id: \.self) { b in
                    toolButton(on: s.brush == b, id: "art.brush.\(b.rawValue)", label: b.rawValue.capitalized) { s.brush = b } content: {
                        sample([(22, 62), (40, 32), (58, 64), (78, 36)], b, 20, s.paint)
                    }
                }
            }
            toolBox("THICKNESS") {
                ForEach(Artwork.widths.indices, id: \.self) { i in
                    toolButton(on: s.width == Artwork.widths[i], id: "art.width.\(i)", label: "Thickness \(i + 1)") { s.width = Artwork.widths[i] } content: {
                        sample([(50, 50)], .marker, [14, 28, 46, 68][i], s.paint)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func toolBox(_ title: String, @ViewBuilder _ buttons: () -> some View) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.pixel(11))
            HStack(spacing: 5) { buttons() }
        }
    }

    private func toolButton(on: Bool, id: String, label: String, pick: @escaping () -> Void, @ViewBuilder content: () -> some View) -> some View {
        Button { pick(); Sounds.shared.play(.pop, volume: 0.5) } label: {
            content().frame(maxWidth: 44).aspectRatio(1, contentMode: .fit)
                // Gray, so white paint shows too.
                .background(Rectangle().fill(Color(hex: on ? "FFD83C" : "E4DCCB")))
                .overlay(Rectangle().stroke(Color.ink, lineWidth: on ? 4 : 2))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(id)
    }

    /// A little stroke to show on a tool's button.
    private func sample(_ p: [(Int, Int)], _ brush: Artwork.Brush, _ width: Double, _ paint: Int) -> some View {
        ArtworkView(art: Artwork(lines: [.init(paint: paint, brush: brush, width: width, points: p.flatMap { [$0.0 * 10, $0.1 * 10] })]))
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

/// One painted line, with its brush. The same every time it's drawn.
private func paintLine(_ l: Artwork.Line, _ color: Color, in c: inout GraphicsContext, _ width: CGFloat) {
    let thick = CGFloat(l.width ?? Artwork.coloringWidth), points = l.path
    switch l.brush ?? .marker {
    case .marker:
        c.stroke(artPath(points, width), with: .color(color), style: artStroke(thick, width))
    case .crayon:
        // Waxy: a see-through line covered in grain, with bits of paper showing.
        c.stroke(artPath(points, width), with: .color(color.opacity(0.45)), style: artStroke(thick, width))
        c.fill(speckles(along: points, gap: 1, count: max(3, Int(thick * 0.8)), radius: thick / 2, even: true, dot: 1.3, width), with: .color(color.opacity(0.9)))
    case .spray:
        // A cloud of dots, thicker in the middle.
        c.fill(speckles(along: points, gap: max(1, thick * 0.2), count: 8 + Int(thick * 0.7), radius: thick * 0.85 + 1, even: false, dot: 0.9, width), with: .color(color))
    }
}

/// Little squares scattered around a line, always the same ones for the same line.
private func speckles(along points: [CGPoint], gap: CGFloat, count: Int, radius: CGFloat, even: Bool, dot: CGFloat, _ width: CGFloat) -> Path {
    let k = width / 100
    var seed: UInt64 = 7, out = Path()
    func next() -> CGFloat {
        seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat(seed >> 40) / CGFloat(1 << 24)
    }
    for p in ArtLesson.spaced(points, by: gap) {
        for _ in 0..<count {
            let a = next() * 2 * .pi, n = next(), d = (even ? n.squareRoot() : n) * radius
            out.addRect(CGRect(x: (p.x + cos(a) * d - dot / 2) * k, y: (p.y + sin(a) * d - dot / 2) * k, width: dot * k, height: dot * k))
        }
    }
    return out
}

/// A drawing: the paint underneath, the pencil lines on top.
struct ArtworkView: View, Equatable {
    let art: Artwork

    var body: some View {
        Canvas { c, s in
            for l in art.lines { if let i = l.paint, Artwork.paints.indices.contains(i) { paintLine(l, Color(hex: Artwork.paints[i]), in: &c, s.width) } }
            for l in art.lines where l.paint == nil { c.stroke(artPath(l.path, s.width), with: .color(.ink), style: artStroke(2.6, s.width)) }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
    }
}

/// The sheet of paper: the drawing so far, the dotted lines to trace, and a pencil showing how.
/// Automatically zooms in smoothly on fine-detail steps, with a 1-tap zoom button and pinch-to-zoom.
private struct ArtBoard: View {
    let session: ArtSession
    let onStep: () -> Void
    @State private var touching = false
    @State private var zoom: CGFloat = 1.0
    @State private var focus = CGPoint(x: 50, y: 50)
    @State private var pinchBase: CGFloat?

    /// Computes a smart zoom & clamped center for a step's lines (zooms in automatically when span < 48).
    private static func stepCamera(for step: ArtLesson.Step?, forceZoom: Bool = false) -> (zoom: CGFloat, center: CGPoint) {
        guard let pts = step?.lines.flatMap({ $0 }), !pts.isEmpty else {
            return (forceZoom ? 2.0 : 1.0, CGPoint(x: 50, y: 50))
        }
        let xs = pts.map(\.x), ys = pts.map(\.y)
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else {
            return (1.0, CGPoint(x: 50, y: 50))
        }
        let span = max(maxX - minX, maxY - minY)
        let targetZoom: CGFloat
        if span < 48 {
            targetZoom = min(2.4, max(1.5, 70 / max(span, 20)))
        } else if forceZoom {
            targetZoom = 2.0
        } else {
            return (1.0, CGPoint(x: 50, y: 50))
        }
        return (targetZoom, clampedCenter(CGPoint(x: (minX + maxX) / 2, y: (minY + maxY) / 2), zoom: targetZoom))
    }

    private static func clampedCenter(_ c: CGPoint, zoom: CGFloat) -> CGPoint {
        let half = 50 / max(1, zoom)
        return CGPoint(x: min(100 - half, max(half, c.x)), y: min(100 - half, max(half, c.y)))
    }

    private func syncZoomForCurrentStep() {
        let cam = Self.stepCamera(for: session.current)
        withAnimation(.spring(duration: 0.4)) {
            zoom = cam.zoom
            focus = cam.center
        }
    }

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack {
                ZStack {
                    Color.white
                    if session.lesson == nil {
                        // Only the line being drawn is redrawn as the finger moves, however much is on the paper.
                        ArtworkView(art: Artwork(lines: session.art.lines.dropLast())).equatable()
                        ArtworkView(art: Artwork(lines: session.art.lines.suffix(1))).equatable()
                    } else {
                        ArtworkView(art: session.art)
                    }
                    if let step = session.current {
                        Canvas { c, s in
                            for (i, line) in step.lines.enumerated() {
                                // Only what's still to be drawn: the dots go as they're drawn over.
                                for (k, p) in line.enumerated() where k % 2 == 0 && !session.covered[i][k] {
                                    let z = (w * 0.016) / max(1, zoom * 0.75)
                                    let r = CGRect(x: p.x * w / 100 - z / 2, y: p.y * w / 100 - z / 2, width: z, height: z)
                                    c.fill(Path(ellipseIn: r.insetBy(dx: -z * 0.9, dy: -z * 0.9)), with: .color(Color(hex: "FFD83C").opacity(0.35)))
                                    c.fill(Path(ellipseIn: r), with: .color(Color(hex: "E8662A")))
                                }
                            }
                        }
                        if !touching, let line = session.nextLine {
                            PencilHint(line: line, width: w, scale: 1 / max(1, zoom * 0.75))
                        }
                    }
                }
                .scaleEffect(zoom)
                .offset(x: (50 - focus.x) * w / 100 * zoom, y: (50 - focus.y) * w / 100 * zoom)
                .clipped()
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in
                            touching = true
                            let px = focus.x + (v.location.x / w - 0.5) * (100 / zoom)
                            let py = focus.y + (v.location.y / w - 0.5) * (100 / zoom)
                            session.draw(to: CGPoint(x: px, y: py))
                        }
                        .onEnded { _ in
                            touching = false
                            if session.lift() { onStep() }
                        }
                )
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { v in
                            let base = pinchBase ?? zoom
                            if pinchBase == nil { pinchBase = zoom }
                            let next = min(3.0, max(1.0, base * v.magnification))
                            zoom = next
                            focus = Self.clampedCenter(focus, zoom: next)
                        }
                        .onEnded { _ in pinchBase = nil }
                )

                // 1-tap Zoom In / Full View button in the corner
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            Sounds.shared.play(.pop, volume: 0.5)
                            withAnimation(.spring(duration: 0.35)) {
                                if zoom > 1.05 {
                                    zoom = 1.0
                                    focus = CGPoint(x: 50, y: 50)
                                } else {
                                    let cam = Self.stepCamera(for: session.current, forceZoom: true)
                                    zoom = cam.zoom
                                    focus = cam.center
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: zoom > 1.05 ? "minus.magnifyingglass" : "plus.magnifyingglass")
                                    .font(.system(size: 13, weight: .bold))
                                Text(zoom > 1.05 ? "1×" : "ZOOM").font(.pixel(10))
                            }
                            .padding(.horizontal, 7).padding(.vertical, 5)
                            .background(Rectangle().fill(Color.white.opacity(0.92)))
                            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                        .padding(6)
                        .accessibilityIdentifier("art.zoom")
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        .onAppear { syncZoomForCurrentStep() }
        .onChange(of: session.step) { syncZoomForCurrentStep() }
        .onChange(of: session.coloring) { if session.coloring { syncZoomForCurrentStep() } }
        .accessibilityElement()
        .accessibilityIdentifier("art.canvas")
        .accessibilityValue(Text(verbatim: session.coloring ? "color" : "step \(session.step)"))
    }
}

/// A pencil going along the next line again and again, showing where to start and which way to go.
private struct PencilHint: View {
    let line: [CGPoint]
    let width: CGFloat
    var scale: CGFloat = 1.0
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
            let time = max(0.9, Double(line.count) * 0.035), cycle = time + 0.7
            let t = ctx.date.timeIntervalSince(start).truncatingRemainder(dividingBy: cycle)
            let p = line[min(Int(t / time * Double(line.count)), line.count - 1)]
            Image(systemName: "pencil").font(.system(size: 34 * scale, weight: .black)).foregroundStyle(Color(hex: "3C7FD8"))
                .shadow(color: .white, radius: 2)
                // The tip is at the bottom left.
                .position(x: p.x * width / 100 + 15 * scale, y: p.y * width / 100 - 15 * scale)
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
