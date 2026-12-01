import AVFoundation
import Foundation

/// Everything the pet says, written the way it should sound. Spoken lines are pre-recorded in the pet's
/// voice (`Voice/line_<key>.m4a`, made by `tools/generate_voice.py` with Chatterbox). Lines in *asterisks*
/// are actions (a trick, purring): shown as subtitles, never spoken. Change or add a line here, then
/// re-run the tool; `everyLineHasARecording` fails until you do.
enum Lines {
    static let oops = "Oopsie!"
    static func piles(_ n: Int) -> String { "Oopsie! \(n) piles!" }
    static let dragFood = "Drag food up to me!"
    static let locked = "Brush your teeth to unlock it!"
    static let dragOnto = "Drag it up onto me!"
    static func ooh(_ place: Item) -> String { "Ooooh, \(place.name)!" }
    static let cleanFirst = "Hmph! Clean up first!"
    static let full = "I'm sooo full!"
    static let lookingGood = "Ooh, looking good!"
    static let poopNo = ["EWWWWWW… that's POOP!", "Yuuuck! No way!", "Nope nope NOPE!"]
    static func tookOff(_ item: Item) -> String { "Took off the \(item.name.lowercased())" }
    static let muchBetter = "Ahhh… much better!"
    static func trick(_ t: Item) -> String { "*\(t.name.uppercased())*" }
    static let notUntilClean = "Hmph! Not until you clean up!"
    static let purr = "*purrrr*"
    static let again = "Hehehe! Again!"
    static let turnOnBrush = "Turn on your sonic brush!"
    static let sparkly = "Sparkly cleeean!"

    /// An action shown in *asterisks*: subtitle only, never spoken.
    static func isAction(_ line: String) -> Bool { line.hasPrefix("*") && line.hasSuffix("*") }

    /// Every line the pet says out loud with this catalog (actions excluded).
    static func all(_ catalog: Catalog) -> [String] {
        var out = PetMood.allCases.map(\.line)
        out += [oops] + (2...9).map(piles)
        out += [dragFood, locked, dragOnto, cleanFirst, full, lookingGood, muchBetter,
                notUntilClean, purr, again, turnOnBrush, sparkly]
        out += poopNo
        out += catalog.items(in: .location).map(ooh)
        out += ItemCategory.wearables.flatMap(catalog.items(in:)).map(tookOff)
        out += catalog.items(in: .action).map(trick)
        var seen = Set<String>()
        return out.filter { !isAction($0) && seen.insert($0).inserted }
    }
}

/// Plays the pet's recorded voice for a line of text (one line at a time).
final class Voice {
    static let shared = Voice()
    private var player: AVAudioPlayer?

    /// Stable 64-bit FNV-1a of the normalized text; the recording is `line_<key>.m4a`.
    static func key(_ text: String) -> String {
        var h: UInt64 = 0xcbf29ce484222325
        for b in text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().utf8 {
            h ^= UInt64(b)
            h = h &* 0x100000001b3
        }
        return String(format: "%016llx", h)
    }

    static func url(for text: String) -> URL? {
        Bundle.main.url(forResource: "line_\(key(text))", withExtension: "m4a")
    }

    func speak(_ text: String) {
        guard !Lines.isAction(text) else { return }  // actions are shown, not said
        _ = Sounds.shared  // sets up the audio session
        guard let url = Self.url(for: text), let p = try? AVAudioPlayer(contentsOf: url) else { return }
        player?.stop()
        player = p
        p.play()
    }
}
