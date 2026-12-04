import Foundation

/// The Piano trick's play-along songs: old Christmas carols (all public domain), arranged to fit the toy
/// piano's keys (C4 to G5). Each step is a note and the word or syllable sung on it.
struct Song: Identifiable, Equatable {
    struct Step: Equatable {
        let note: String
        let lyric: String
    }

    let id: String
    let title: String
    let steps: [Step]

    /// `score` is "note:syllable" pairs separated by spaces, e.g. "E4:Jin E4:gle E4:bells".
    init(_ id: String, _ title: String, _ score: String) {
        self.id = id
        self.title = title
        steps = score.split(whereSeparator: \.isWhitespace).map { pair in
            let parts = pair.split(separator: ":", maxSplits: 1)
            return Step(note: String(parts[0]), lyric: parts.count > 1 ? String(parts[1]).replacingOccurrences(of: "_", with: " ") : "")
        }
    }

    static let all: [Song] = [
        Song("jingle_bells", "Jingle Bells", """
            E4:Jin E4:gle E4:bells E4:jin E4:gle E4:bells E4:jin G4:gle C4:all D4:the E4:way!
            F4:Oh F4:what F4:fun F4:it F4:is E4:to E4:ride E4:in E4:a D4:one D4:horse E4:o D4:pen G4:sleigh!
            E4:Jin E4:gle E4:bells E4:jin E4:gle E4:bells E4:jin G4:gle C4:all D4:the E4:way!
            F4:Oh F4:what F4:fun F4:it F4:is E4:to E4:ride E4:in E4:a G4:one G4:horse F4:o D4:pen C4:sleigh!
            """),
        Song("merry_christmas", "We Wish You a Merry Christmas", """
            G4:We C5:wish C5:you D5:a C5:mer B4:ry A4:Christ A4:mas,
            A4:we D5:wish D5:you E5:a D5:mer C5:ry B4:Christ G4:mas,
            G4:we E5:wish E5:you F5:a E5:mer D5:ry C5:Christ A4:mas
            G4:and G4:a A4:hap D5:py B4:New C5:Year!
            """),
        Song("deck_the_halls", "Deck the Halls", """
            C5:Deck As4:the A4:halls G4:with F4:boughs G4:of A4:hol F4:ly,
            G4:fa A4:la As4:la G4:la A4:la, G4:la F4:la E4:la F4:la!
            C5:'Tis As4:the A4:sea G4:son F4:to G4:be A4:jol F4:ly,
            G4:fa A4:la As4:la G4:la A4:la, G4:la F4:la E4:la F4:la!
            """),
        Song("silent_night", "Silent Night", """
            G4:Si A4:~ G4:lent E4:night, G4:ho A4:~ G4:ly E4:night,
            D5:all D5:is B4:calm, C5:all C5:is G4:bright
            """),
        Song("joy_to_the_world", "Joy to the World", """
            C5:Joy B4:to A4:the G4:world! F4:The E4:Lord D4:is C4:come.
            G4:Let A4:earth A4:re B4:ceive B4:her C5:King!
            """),
    ]

    /// The toy piano's keys, low to high.
    static let whiteKeys = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5", "D5", "E5", "F5", "G5"]
    /// Black keys, each with the white key it sits just after.
    static let blackKeys: [(note: String, after: String)] = [
        ("Cs4", "C4"), ("Ds4", "D4"), ("Fs4", "F4"), ("Gs4", "G4"), ("As4", "A4"),
        ("Cs5", "C5"), ("Ds5", "D5"), ("Fs5", "F5"),
    ]
    static var keys: [String] { whiteKeys + blackKeys.map(\.note) }
}
