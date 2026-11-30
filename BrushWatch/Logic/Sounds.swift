import AVFoundation
import Foundation

/// Plays the recorded sounds in `Sounds/`. `Sounds.json` groups the clips by kind; each play picks one at random.
/// Change which clips belong to which kind by editing that file.
final class Sounds {
    enum Kind: String {
        case fart, bigFart, chew, dying, pop, retch, sneeze, silly
    }

    static let shared = Sounds()

    private var clips: [String: [URL]] = [:]
    /// Players in flight (kept alive until they finish; sounds may overlap).
    private var playing: [AVAudioPlayer] = []
    private var lastPlayed: [Kind: Date] = [:]

    private init() {
        // Ambient: mixes with other audio and respects the silent switch.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        guard let url = Bundle.main.url(forResource: "Sounds", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let manifest = try? JSONDecoder().decode([String: [String]].self, from: data) else { return }
        for (kind, files) in manifest {
            clips[kind] = files.compactMap { f in
                let parts = f.split(separator: ".")
                return Bundle.main.url(forResource: String(parts[0]), withExtension: parts.count > 1 ? String(parts[1]) : nil)
            }
        }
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

    func play(named kind: String?, volume: Float = 1) {
        play(Kind(rawValue: kind ?? "") ?? .silly, volume: volume)
    }
}
