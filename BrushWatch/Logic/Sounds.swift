import AVFoundation
import Foundation

/// Plays the game's sounds from `Sounds/` and the background music.
///
/// `Sounds.json` groups clips by kind; each play picks one at random. Farts and chewing come from our
/// recording; pops, boing, whoosh and purr are generated. Farts only ever play when the pet poops.
/// Music: "Flowerbed Fields [Loop]" by Zane Little Music, CC0 (opengameart.org/content/flowerbed-fields-loop).
final class Sounds {
    enum Kind: String {
        case fart, bigFart, chew, pop, boing, whoosh, purr
    }

    static let shared = Sounds()

    private var clips: [String: [URL]] = [:]
    /// One-shot players in flight (kept alive until they finish; sounds may overlap).
    private var playing: [AVAudioPlayer] = []
    private var loops: [Kind: AVAudioPlayer] = [:]
    private var lastPlayed: [Kind: Date] = [:]
    private var music: AVAudioPlayer?

    static let musicVolume: Float = 0.28
    private static let musicKey = "musicOn"

    /// Whether background music plays. Remembered between launches; on by default.
    var musicOn: Bool {
        get { UserDefaults.standard.object(forKey: Self.musicKey) as? Bool ?? true }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.musicKey)
            newValue ? startMusic() : music?.pause()
        }
    }

    private init() {
        // Ambient: mixes with other audio and respects the silent switch.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        guard let url = Bundle.main.url(forResource: "Sounds", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let manifest = try? JSONDecoder().decode([String: [String]].self, from: data) else { return }
        for (kind, files) in manifest {
            clips[kind] = files.compactMap(Self.bundled)
        }
    }

    private static func bundled(_ file: String) -> URL? {
        let parts = file.split(separator: ".")
        return Bundle.main.url(forResource: String(parts[0]), withExtension: parts.count > 1 ? String(parts[1]) : nil)
    }

    /// Plays a random clip of `kind`. `minGap` drops plays that come too quickly after the last one of the same kind.
    func play(_ kind: Kind, volume: Float = 1, minGap: TimeInterval = 0) {
        if minGap > 0, let last = lastPlayed[kind], Date().timeIntervalSince(last) < minGap { return }
        guard let url = clips[kind.rawValue]?.randomElement(),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        lastPlayed[kind] = Date()
        player.volume = volume
        playing.removeAll { !$0.isPlaying }
        playing.append(player)
        player.play()
    }

    /// A trick's sound from the catalog; nothing if it has none.
    func play(named kind: String?, volume: Float = 1) {
        guard let kind = Kind(rawValue: kind ?? "") else { return }
        play(kind, volume: volume)
    }

    /// Loops a sound until `stopLoop` (e.g. purring while held).
    func startLoop(_ kind: Kind, volume: Float = 1) {
        guard loops[kind] == nil, let url = clips[kind.rawValue]?.first,
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = volume
        loops[kind] = player
        player.play()
    }

    func stopLoop(_ kind: Kind) {
        loops[kind]?.stop()
        loops[kind] = nil
    }

    /// Starts the background music if it's switched on.
    func startMusic() {
        guard musicOn else { return }
        if music == nil, let url = Self.bundled("music_flowerbed_fields.m4a"),
           let player = try? AVAudioPlayer(contentsOf: url) {
            player.numberOfLoops = -1
            player.volume = Self.musicVolume
            music = player
        }
        if music?.isPlaying == false { music?.play() }
    }
}
