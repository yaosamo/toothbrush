import SwiftUI

/// The Piano trick: a toy keyboard that slides up from the bottom. Pick a Christmas song and the next key to
/// press glows (with its word underneath); or free play. Keys are rainbow colored like a kids' piano, and the
/// song's notes show in the same colors, so you can follow along without reading music.
struct PianoPanel: View {
    /// A key was played (the pet bops along).
    var onNote: (String) -> Void
    /// The whole song was played through.
    var onSong: (Song) -> Void
    var onClose: () -> Void

    @State private var song: Song? = Song.all.first
    @State private var step = 0
    @State private var down: Set<String> = []
    @State private var bounce = false

    private var target: String? {
        guard let song, step < song.steps.count else { return nil }
        return song.steps[step].note
    }

    var body: some View {
        VStack(spacing: 10) {
            header
            songPicker
            if let song { guide(song) } else {
                Text("Free play! Tap any key.").font(.pixel(14)).frame(height: 44)
            }
            keyboard.frame(height: 128)
        }
        .padding(.horizontal, 12)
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
        .accessibilityValue("\(song?.id ?? "free"):\(step)")
    }

    private var header: some View {
        HStack {
            Text("PIANO").font(.pixel(20)).foregroundStyle(.white)
            Spacer()
            if let song {
                Text("\(min(step, song.steps.count))/\(song.steps.count)").font(.pixel(13)).foregroundStyle(.white.opacity(0.8))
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
                chip("Free play", id: "free", on: song == nil) { song = nil; step = 0 }
                ForEach(Song.all) { s in
                    chip(s.title, id: s.id, on: song == s) { song = s; step = 0 }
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

    /// The song's words, a few at a time, each on its key's color; the one to play now is big.
    private func guide(_ song: Song) -> some View {
        let lo = max(0, min(step - 1, song.steps.count - 5)), hi = min(song.steps.count, lo + 5)
        return HStack(spacing: 5) {
            ForEach(lo..<hi, id: \.self) { i in
                let s = song.steps[i], now = i == step
                Text(s.lyric.isEmpty ? "♪" : s.lyric)
                    .font(.pixel(now ? 17 : 12)).lineLimit(1).minimumScaleFactor(0.6)
                    .foregroundStyle(Self.isBlack(s.note) ? .white : Color.ink)
                    .padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: now ? 40 : 30)
                    .background(Self.color(s.note))
                    .overlay(Rectangle().stroke(Color.ink, lineWidth: now ? 3 : 2))
                    .opacity(i < step ? 0.35 : 1)
                    .scaleEffect(now && bounce ? 1.06 : 1)
            }
        }
        .frame(height: 44)
        .animation(.snappy, value: step)
    }

    private var keyboard: some View {
        GeometryReader { geo in
            let n = CGFloat(Song.whiteKeys.count), w = geo.size.width / n
            ZStack(alignment: .topLeading) {
                HStack(spacing: 0) {
                    ForEach(Song.whiteKeys, id: \.self) { k in
                        key(k, black: false).frame(width: w, height: geo.size.height)
                    }
                }
                ForEach(Song.blackKeys, id: \.note) { b in
                    let i = CGFloat(Song.whiteKeys.firstIndex(of: b.after) ?? 0)
                    key(b.note, black: true)
                        .frame(width: w * 0.62, height: geo.size.height * 0.58)
                        .offset(x: (i + 1) * w - w * 0.31)
                }
            }
        }
    }

    private func key(_ note: String, black: Bool) -> some View {
        let isTarget = note == target, pressed = down.contains(note)
        return ZStack(alignment: .bottom) {
            Rectangle().fill(black ? Color(hex: "241C29") : Color.white)
            // Each key has its color as a stripe (whole key lit when it's the one to play).
            Rectangle().fill(Self.color(note)).frame(height: black ? 8 : 22).opacity(black ? 0.9 : 1)
            if isTarget {
                Rectangle().fill(Color(hex: "F2C230").opacity(0.65))
                // A bouncing arrow on the key itself, pointing at where to press.
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: black ? 11 : 15, weight: .black)).foregroundStyle(Color(hex: "E83A2A"))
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
        guard let song, note == target else { return }
        step += 1
        if step >= song.steps.count {
            onSong(song)
            Task {
                try? await Task.sleep(for: .seconds(2.5))
                if self.song == song { withAnimation { step = 0 } }
            }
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
