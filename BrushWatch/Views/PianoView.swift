import SwiftUI

/// Playing along: the song's notes come down in time and each should be played as it reaches its key. A note
/// nobody has played yet waits there (the song waits too), and one played early is fine: the song catches up.
/// So there's no way to lose, only stars for good timing.
@MainActor
@Observable
final class PianoFlow {
    enum Hit: Equatable { case perfect, good, fine }

    let song: Song
    /// Where the song is, in beats. Starts a little before the first note so it can be seen coming.
    private(set) var beat = -PianoFlow.ahead
    /// The note to play next.
    private(set) var step = 0
    /// The next note is at its key: now!
    private(set) var due = false
    private(set) var stars = 0
    private(set) var lastHit: (hit: Hit, step: Int)?
    /// How long the next note has been waiting, in seconds.
    @ObservationIgnored private var waited = 0.0

    /// How many beats ahead notes come into view.
    static let ahead = 3.0

    init(_ song: Song) { self.song = song }

    var target: Song.Step? { step < song.steps.count ? song.steps[step] : nil }
    private var perSecond: Double { song.tempo / 60 }

    func advance(_ dt: TimeInterval) {
        let dt = min(max(dt, 0), 0.05)
        guard let target else { beat += dt * perSecond; return }
        // Played ahead of the song: hurry to the last note played.
        let played = step > 0 ? song.steps[step - 1].start : -.infinity
        if beat < played {
            beat = min(beat + dt * perSecond * 7, played)
        } else {
            let next = beat + dt * perSecond
            if next >= target.start { waited += (next - target.start) / perSecond }
            beat = min(next, target.start)
        }
        let now = target.start - beat < 0.3 * perSecond
        if now != due { due = now }
    }

    /// A key was pressed. Returns how well timed it was, or nil if it isn't the next note.
    @discardableResult
    func play(_ note: String) -> Hit? {
        guard let target, note == target.note else { return nil }
        let off = max((target.start - beat) / perSecond, waited)
        let hit: Hit = off < 0.28 ? .perfect : off < 0.6 ? .good : .fine
        if hit == .perfect { stars += 1 }
        lastHit = (hit, step)
        step += 1
        waited = 0
        due = false
        return hit
    }
}

/// The Piano trick: a toy keyboard that slides up from the bottom. Pick a Christmas song and its notes fall onto
/// the keys in time, with their words on them; or free play. Keys are rainbow colored like a kids' piano, and the
/// song's notes have the same colors, so you can follow along without reading music.
struct PianoPanel: View {
    /// A key was played (the pet bops along).
    var onNote: (String) -> Void
    /// The whole song was played through.
    var onSong: (Song) -> Void
    var onClose: () -> Void

    /// The song being played (nil: free play).
    @State private var flow: PianoFlow? = Song.all.first.map(PianoFlow.init)
    @State private var down: Set<String> = []
    @State private var bounce = false

    private var song: Song? { flow?.song }

    /// The keys, and what's over them, are this tall in all, whatever is shown.
    private static let laneHeight: CGFloat = 156, songKeyHeight: CGFloat = 132, rowHeight: CGFloat = 112

    var body: some View {
        VStack(spacing: 10) {
            header
            if let flow {
                VStack(spacing: 0) {
                    FallingNotes(flow: flow, keys: flow.song.whiteKeys).frame(height: Self.laneHeight)
                    row(flow.song.whiteKeys).frame(height: Self.songKeyHeight)
                }
            } else {
                Text("Free play! Tap any key.").font(.pixel(14)).foregroundStyle(.white).frame(height: 47)
                // Two rows of an octave each, high notes above low ones, so the keys are big enough for small
                // fingers. The same note is in the same place (and color) in both.
                VStack(spacing: 7) {
                    row(Song.whiteKeys.filter { $0.hasSuffix("5") }).frame(height: Self.rowHeight)
                    row(Song.whiteKeys.filter { $0.hasSuffix("4") }).frame(height: Self.rowHeight)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                // Wood, with the lid's dark edge along the top.
                LinearGradient(colors: [Color(hex: "8A4A28"), Color(hex: "6B3520")], startPoint: .top, endPoint: .bottom)
                Rectangle().fill(Color(hex: "C0392B")).frame(height: 8)
                Rectangle().fill(Color.ink).frame(height: 3)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .onAppear {
            Sounds.shared.preloadPiano()
            withAnimation(.easeInOut(duration: 0.45).repeatForever()) { bounce = true }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("piano")
        .accessibilityValue("\(song?.id ?? "free"):\(flow?.step ?? 0)")
    }

    /// The songs, the stars so far, and the X, all in one row to leave room for the keys.
    private var header: some View {
        HStack(spacing: 8) {
            songPicker
            if let flow {
                HStack(spacing: 3) {
                    Image(systemName: "star.fill").font(.system(size: 13)).foregroundStyle(Color(hex: "FFE25A"))
                    Text("\(flow.stars)").font(.pixel(14)).foregroundStyle(.white).contentTransition(.numericText())
                }
                .fixedSize()
                .accessibilityElement()
                .accessibilityIdentifier("piano.stars")
                .accessibilityValue("\(flow.stars)")
            }
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 14, weight: .black)).frame(width: 18, height: 18)
                    .padding(7).pixelPanel()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("piano.close")
        }
    }

    private var songPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("Free play", id: "free", on: song == nil) { flow = nil }
                ForEach(Song.all) { s in
                    chip(s.title, id: s.id, on: song == s) { flow = PianoFlow(s) }
                }
            }
            .padding(.vertical, 3).padding(.horizontal, 2)
        }
    }

    private func chip(_ title: String, id: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Sounds.shared.play(.pop, volume: 0.5)
            withAnimation(.snappy) { action() }
        } label: {
            Text(title).font(.pixel(12)).lineLimit(1)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(on ? Color(hex: "F2C230") : Color.white)
                .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
                .background(Rectangle().fill(Color.ink).offset(x: 2, y: 2))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("piano.song.\(id)")
    }

    /// A row of white keys with the black ones between them.
    private func row(_ white: [String]) -> some View {
        GeometryReader { geo in
            let w = geo.size.width / CGFloat(white.count)
            ZStack(alignment: .topLeading) {
                HStack(spacing: 0) {
                    ForEach(white, id: \.self) { k in
                        key(k, black: false).frame(width: w, height: geo.size.height)
                    }
                }
                ForEach(Song.blackKeys.filter { white.dropLast().contains($0.after) }, id: \.note) { b in
                    let i = CGFloat(white.firstIndex(of: b.after) ?? 0), bw = min(w * 0.6, 34)
                    key(b.note, black: true)
                        .frame(width: bw, height: geo.size.height * 0.5)
                        .offset(x: (i + 1) * w - bw / 2)
                }
            }
        }
    }

    private func key(_ note: String, black: Bool) -> some View {
        let isTarget = note == flow?.target?.note, now = isTarget && flow?.due == true, pressed = down.contains(note)
        return ZStack(alignment: .bottom) {
            Rectangle().fill(black ? Color(hex: "241C29") : Color.white)
            // Each key has its color as a stripe (whole key lit when it's the one to play).
            Rectangle().fill(Self.color(note)).frame(height: black ? 8 : 22).opacity(black ? 0.9 : 1)
            if now {
                Rectangle().fill(Color(hex: "F2C230").opacity(0.65))
                // A bouncing arrow on the key itself, pointing at where to press.
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: black ? 15 : 20, weight: .black)).foregroundStyle(Color(hex: "E83A2A"))
                    .offset(y: bounce ? -4 : -10)
                    .padding(.bottom, black ? 10 : 24)
            }
        }
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        .brightness(pressed ? -0.18 : 0)
        .offset(y: pressed ? 2 : 0)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !down.contains(note) else { return }
                    down.insert(note)
                    press(note)
                }
                .onEnded { _ in down.remove(note) }
        )
        .accessibilityElement()
        .accessibilityIdentifier("piano.key.\(note)")
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(isTarget ? "next" : "")
    }

    private func press(_ note: String) {
        Sounds.shared.playNote(note)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onNote(note)
        guard let flow, flow.play(note) != nil, flow.target == nil else { return }
        onSong(flow.song)
        Task {
            try? await Task.sleep(for: .seconds(3))
            if self.flow === flow { withAnimation { self.flow = PianoFlow(flow.song) } }
        }
    }

    // MARK: Colors

    static func isBlack(_ note: String) -> Bool { note.contains("s") }

    /// Kids' piano colors: C red, D orange, E yellow, F green, G teal, A blue, B purple (black keys dark).
    static func color(_ note: String) -> Color {
        if isBlack(note) { return Color(hex: "3A3046") }
        switch note.first {
        case "C": return Color(hex: "F0524A")
        case "D": return Color(hex: "FF9A3D")
        case "E": return Color(hex: "F7D23E")
        case "F": return Color(hex: "70D63C")
        case "G": return Color(hex: "3CC8B4")
        case "A": return Color(hex: "4A8CF0")
        default: return Color(hex: "A65CF0")
        }
    }
}

/// The song's notes coming down in their keys' lanes. A note's bottom edge meets its key when it's time to play
/// it, and the longer it is the longer the note lasts.
private struct FallingNotes: View {
    let flow: PianoFlow
    let keys: [String]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width / CGFloat(keys.count), h = geo.size.height
            let perBeat = h / CGFloat(PianoFlow.ahead)
            TimelineView(.animation) { ctx in
                ZStack(alignment: .topLeading) {
                    lanes(w: w, h: h)
                    ForEach(visible, id: \.self) { i in
                        let s = flow.song.steps[i], black = PianoPanel.isBlack(s.note)
                        let tall = max(CGFloat(s.beats) * perBeat - 4, 22), wide = black ? w * 0.8 : w - 6
                        note(s, next: i == flow.step)
                            .frame(width: wide, height: tall)
                            .offset(x: center(s.note, w) - wide / 2, y: h - CGFloat(s.start - flow.beat) * perBeat - tall)
                            .transition(.identity)
                    }
                    if let last = flow.lastHit { Cheer(hit: last.hit).position(x: min(max(center(flow.song.steps[last.step].note, w), 46), geo.size.width - 46), y: h - 34).id(last.step) }
                    // Where to play them.
                    Rectangle().fill(Color(hex: "FFE25A")).frame(height: 4).offset(y: h - 4)
                }
                .onChange(of: ctx.date) { old, new in flow.advance(new.timeIntervalSince(old)) }
            }
        }
        .clipped()
        .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var visible: [Int] {
        flow.song.steps.indices.filter { $0 >= flow.step && flow.song.steps[$0].start < flow.beat + PianoFlow.ahead }
    }

    /// The middle of a key. Black ones sit on the line after their white key.
    private func center(_ note: String, _ w: CGFloat) -> CGFloat {
        if let i = keys.firstIndex(of: note) { return (CGFloat(i) + 0.5) * w }
        let after = Song.blackKeys.first { $0.note == note }?.after
        return CGFloat((keys.firstIndex { $0 == after } ?? 0) + 1) * w
    }

    private func lanes(w: CGFloat, h: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(keys, id: \.self) { k in
                Rectangle().fill(PianoPanel.color(k).opacity(0.22))
                    .overlay(alignment: .trailing) { Rectangle().fill(Color.ink.opacity(0.5)).frame(width: 1) }
                    .frame(width: w, height: h)
            }
        }
        .background(Color(hex: "2A1A24"))
    }

    private func note(_ s: Song.Step, next: Bool) -> some View {
        ZStack(alignment: .bottom) {
            Rectangle().fill(PianoPanel.color(s.note))
            Rectangle().fill(.white.opacity(0.3)).frame(height: 4).frame(maxHeight: .infinity, alignment: .top)
            Text(s.lyric.isEmpty || s.lyric == "~" ? "♪" : s.lyric).font(.pixel(13)).lineLimit(1).minimumScaleFactor(0.55)
                .foregroundStyle(PianoPanel.isBlack(s.note) ? .white : Color.ink)
                .padding(.horizontal, 2).padding(.bottom, 6)
        }
        .overlay(Rectangle().strokeBorder(next ? Color.white : Color.ink, lineWidth: next ? 3 : 2))
    }

    /// "PERFECT!" pops up over the key and floats away.
    private struct Cheer: View {
        let hit: PianoFlow.Hit
        @State private var gone = false
        var body: some View {
            HStack(spacing: 3) {
                if hit == .perfect { Image(systemName: "star.fill").font(.system(size: 13)) }
                if hit != .fine { Text(hit == .perfect ? "PERFECT!" : "GOOD!").font(.pixel(13)) }
            }
            .foregroundStyle(hit == .perfect ? Color(hex: "FFE25A") : .white)
            .shadow(color: .ink, radius: 0, x: 2, y: 2)
            .fixedSize()
            .offset(y: gone ? -44 : 0).opacity(gone ? 0 : 1)
            .onAppear { withAnimation(.easeOut(duration: 0.7)) { gone = true } }
        }
    }
}

/// A little upright piano that stands next to the pet while it plays.
struct ToyPiano: View {
    var body: some View {
        PixelSprite(rows: Self.rows, palette: [
            "K": Color.ink, "B": Color(hex: "8A4A28"), "b": Color(hex: "6B3520"), "R": Color(hex: "C0392B"),
            "W": .white, "k": Color(hex: "241C29"), "Y": Color(hex: "F2C230"),
        ])
        .aspectRatio(18 / 17, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityIdentifier("toy.piano")
    }

    static let rows = [
        "KKKKKKKKKKKKKKKKKK",
        "KRRRRRRRRRRRRRRRRK",
        "KBBBBBBBBBBBBBBBBK",
        "KBbbbbbbbbbbbbbbBK",
        "KBbYbbbbbbbbbbYbBK",
        "KBbbbbbbbbbbbbbbBK",
        "KBBBBBBBBBBBBBBBBK",
        "KKKKKKKKKKKKKKKKKK",
        "KWkWkWWkWkWkWWkWWK",
        "KWkWkWWkWkWkWWkWWK",
        "KWWWWWWWWWWWWWWWWK",
        "KKKKKKKKKKKKKKKKKK",
        "KBBBBBBBBBBBBBBBBK",
        "KBbbbbbbbbbbbbbbBK",
        "KBBBBBBBBBBBBBBBBK",
        "KBK............KBK",
        "KKK............KKK",
    ]
}
