import Foundation

/// The Piano trick's play-along songs: old Christmas carols (all public domain), arranged to fit the toy
/// piano's keys (C4 to B5). Each step is a note, how long it lasts, and the word or syllable sung on it.
struct Song: Identifiable, Equatable {
    struct Step: Equatable {
        let note: String
        let lyric: String
        /// How long it lasts, and when it starts, in beats.
        let beats: Double
        let start: Double
    }

    let id: String
    let title: String
    /// Beats a minute. On the slow side, for small hands.
    let tempo: Double
    let steps: [Step]

    /// `score` is "note:syllable" pairs separated by spaces, with the length in beats if it isn't one:
    /// "E4:Jin E4:gle E4*2:bells".
    init(_ id: String, _ title: String, tempo: Double, _ score: String) {
        self.id = id
        self.title = title
        self.tempo = tempo
        var at = 0.0
        steps = score.split(whereSeparator: \.isWhitespace).map { pair in
            let parts = pair.split(separator: ":", maxSplits: 1), note = parts[0].split(separator: "*")
            let beats = note.count > 1 ? Double(note[1]) ?? 1 : 1
            defer { at += beats }
            return Step(note: String(note[0]), lyric: parts.count > 1 ? String(parts[1]).replacingOccurrences(of: "_", with: " ") : "",
                        beats: beats, start: at)
        }
    }

    static let all: [Song] = [
        Song("jingle_bells", "Jingle Bells", tempo: 92, """
            E4:Jin E4:gle E4*2:bells E4:jin E4:gle E4*2:bells E4:jin G4:gle C4*1.5:all D4*0.5:the E4*4:way!
            F4:Oh F4:what F4*1.5:fun F4*0.5:it F4:is E4:to E4:ride E4*0.5:in E4*0.5:a E4:one D4:horse D4:o E4:pen D4*2:sleigh, G4*2:hey!
            E4:Jin E4:gle E4*2:bells E4:jin E4:gle E4*2:bells E4:jin G4:gle C4*1.5:all D4*0.5:the E4*4:way!
            F4:Oh F4:what F4*1.5:fun F4*0.5:it F4:is E4:to E4:ride E4*0.5:in E4*0.5:a G4:one G4:horse F4:o D4:pen C4*4:sleigh!
            """),
        Song("merry_christmas", "We Wish You a Merry Christmas", tempo: 84, """
            G4:We C5:wish C5*0.5:you D5*0.5:a C5*0.5:mer B4*0.5:ry A4:Christ A4:mas,
            A4:we D5:wish D5*0.5:you E5*0.5:a D5*0.5:mer C5*0.5:ry B4:Christ G4:mas,
            G4:we E5:wish E5*0.5:you F5*0.5:a E5*0.5:mer D5*0.5:ry C5:Christ A4:mas
            G4*0.5:and G4*0.5:a A4:hap D5:py B4:New C5*2:Year!
            """),
        Song("deck_the_halls", "Deck the Halls", tempo: 80, """
            C5*1.5:Deck As4*0.5:the A4:halls G4:with F4:boughs G4:of A4:hol F4:ly,
            G4*0.5:fa A4*0.5:la As4*0.5:la G4*0.5:la A4*1.5:la, G4*0.5:la F4:la E4:la F4*2:la!
            C5*1.5:'Tis As4*0.5:the A4:sea G4:son F4:to G4:be A4:jol F4:ly,
            G4*0.5:fa A4*0.5:la As4*0.5:la G4*0.5:la A4*1.5:la, G4*0.5:la F4:la E4:la F4*2:la!
            """),
        Song("silent_night", "Silent Night", tempo: 84, """
            G4*1.5:Si A4*0.5:~ G4:lent E4*3:night, G4*1.5:ho A4*0.5:~ G4:ly E4*3:night,
            D5*2:all D5:is B4*3:calm, C5*2:all C5:is G4*3:bright
            """),
        Song("joy_to_the_world", "Joy to the World", tempo: 100, """
            C5*2:Joy B4*1.5:to A4*0.5:the G4*3:world! F4:The E4*2:Lord D4*2:is C4*3:come.
            G4:Let A4*3:earth A4:re B4*3:ceive B4:her C5*4:King!
            """),
    ]

    /// The white keys this song needs, lowest to highest: few enough to make them big.
    var whiteKeys: [String] {
        let used = steps.flatMap { step -> [Int] in
            if let i = Self.whiteKeys.firstIndex(of: step.note) { return [i] }
            // A black key needs the white ones on both sides.
            guard let b = Self.blackKeys.first(where: { $0.note == step.note }), let i = Self.whiteKeys.firstIndex(of: b.after) else { return [] }
            return [i, i + 1]
        }
        guard let lo = used.min(), let hi = used.max() else { return [] }
        return Array(Self.whiteKeys[lo...min(hi, Self.whiteKeys.count - 1)])
    }

    /// The toy piano's keys, low to high.
    /// Two octaves; free play shows each as its own row.
    static let whiteKeys = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5", "D5", "E5", "F5", "G5", "A5", "B5"]
    /// Black keys, each with the white key it sits just after.
    static let blackKeys: [(note: String, after: String)] = [
        ("Cs4", "C4"), ("Ds4", "D4"), ("Fs4", "F4"), ("Gs4", "G4"), ("As4", "A4"),
        ("Cs5", "C5"), ("Ds5", "D5"), ("Fs5", "F5"), ("Gs5", "G5"), ("As5", "A5"),
    ]
    static var keys: [String] { whiteKeys + blackKeys.map(\.note) }
}
