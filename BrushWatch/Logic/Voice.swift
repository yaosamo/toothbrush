import AVFoundation
import Foundation

/// The moments the pet speaks, each with one or more recorded takes (our own recordings, cleaned and
/// pitched up by `tools/process_voice_lines.py`, listed in `Voice/voice.json`). A random take plays and its
/// text is the subtitle.
enum VoiceLine: String, CaseIterable {
    case foodThanks, brushPrompt, poopUneasy, poopAngry, poopOne, poopMany, relief, refusePoop, cleanFirst
    case hungry, full, dressNice, dressAsk, teleport, locked, notUntilClean, purr, giggle, tickle
    case brushGrab, brushStart, brushDone
}

/// Subtitles that are actions, not speech: shown in *asterisks*, never spoken.
enum Lines {
    static func trick(_ t: Item) -> String { "*\(t.name.uppercased())*" }
    static func isAction(_ line: String) -> Bool { line.hasPrefix("*") && line.hasSuffix("*") }
}

/// Plays the pet's recorded voice (one line at a time).
final class Voice {
    struct Clip: Decodable, Equatable {
        let file: String
        let text: String
    }

    static let shared = Voice()
    private(set) var clips: [String: [Clip]] = [:]
    private var player: AVAudioPlayer?

    private init() {
        guard let url = Bundle.main.url(forResource: "voice", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let manifest = try? JSONDecoder().decode([String: [Clip]].self, from: data) else { return }
        clips = manifest
    }

    static func url(for clip: Clip) -> URL? {
        let parts = clip.file.split(separator: ".")
        return Bundle.main.url(forResource: String(parts[0]), withExtension: parts.count > 1 ? String(parts[1]) : nil)
    }

    /// Whether the pet is talking right now.
    var isSpeaking: Bool { player?.isPlaying ?? false }

    /// Says a random take of `line`. Returns its subtitle and length (nil if there's no recording).
    @discardableResult
    func say(_ line: VoiceLine) -> (text: String, duration: TimeInterval)? {
        _ = Sounds.shared  // sets up the audio session
        guard let clip = clips[line.rawValue]?.randomElement(), let url = Self.url(for: clip),
              let p = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player?.stop()
        player = p
        p.volume = Sounds.muted ? 0 : 1
        p.play()
        Sounds.shared.duck(for: p.duration + 0.2)
        return (clip.text, p.duration)
    }

    func stop() { player?.stop() }
}
