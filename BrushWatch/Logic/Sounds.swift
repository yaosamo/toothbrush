import AVFoundation
import Foundation

/// Plays the game's sounds from `Sounds/` and the background music.
///
/// `Sounds.json` groups clips by kind; each play picks one at random. Farts come from our recording;
/// chewing, pops, boing and whoosh are generated. Farts only ever play when the pet poops.
/// (The pet's voice, giggles and purrs are in `Voice`.)
/// Music (both CC0, from OpenGameArt): home is "Flowerbed Fields [Loop]" by Zane Little Music
/// (opengameart.org/content/flowerbed-fields-loop); brushing is "Jump" by ThePixel (opengameart.org/content/jump).
/// Space is our own: synthesized pads and twinkling bells (`tools/space_music.py`).
final class Sounds {
    enum Kind: String {
        case fart, bigFart, chew, pop, boing, whoosh
        /// Kung fu: a quick swish and a thump (generated).
        case hit
        /// Laser Eyes zap (generated).
        case laser
        /// A spaceship blown up by the laser.
        case boom
        /// The Treasure Detector's beep (generated).
        case beep
        /// Germs brushed away, one per exit: spins off, squashed flat, rockets away, boing-pops, faints.
        case germSpin, germSplat, germZoom, germBoing, germFaint
        /// Tiny high-pitched farts (from our recordings) a germ lets out when it's squashed.
        case germFart
    }

    static let shared = Sounds()

    /// Silent under tests (UI tests launch with `-uiTesting`; unit tests run inside the app). Sounds still "play"
    /// at volume 0, so their lengths and timings stay the same.
    static let muted = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    private var clips: [String: [URL]] = [:]
    /// One-shot players in flight (kept alive until they finish; sounds may overlap).
    private var playing: [AVAudioPlayer] = []
    private var loops: [Kind: AVAudioPlayer] = [:]
    private var lastPlayed: [Kind: Date] = [:]
    enum Track: String {
        case home = "music_flowerbed_fields.m4a"
        case brushing = "music_jump_brushing.m4a"
        /// Original ambient loop (generated for the game): plays while the pet is in space.
        case space = "music_space.m4a"
        /// Museum themes (CC0); sources and credits are in README.md.
        case museum = "music_museum_lobby.m4a"
        case museumMoon = "music_museum_moon.m4a"
        case museumTreasure = "music_museum_treasure.m4a"
        case museumGems = "music_museum_gems.m4a"
        case museumFossils = "music_museum_fossils.m4a"
        case museumSea = "music_crystal_cave.m4a"
        /// Art Class themes (CC0, picked randomly on entry); sources and credits are in README.md.
        case artCalmPiano = "music_art_calm_piano.m4a"
        case artAppleCider = "music_art_apple_cider.m4a"
        case artEmptyStretch = "music_art_empty_stretch.m4a"

        static let artTracks: [Track] = [.artCalmPiano, .artAppleCider, .artEmptyStretch]
        static func randomArtTrack() -> Track { artTracks.randomElement() ?? .artCalmPiano }

        static func museumTrack(for room: Exhibit.Wing?) -> Track {
            switch room {
            case nil: .museum
            case .moon: .museumMoon
            case .treasure: .museumTreasure
            case .gems: .museumGems
            case .fossils: .museumFossils
            case .shells: .museumSea
            }
        }
    }
    /// The current home, space or museum theme to return to after brushing.
    private(set) var homeTrack: Track = .home

    /// The home screen's music changed (into space or back). Switches now unless brushing music is on.
    func setHomeTrack(_ t: Track) {
        homeTrack = t
        if track != .brushing { switchMusic(to: t) }
    }
    private var music: [Track: AVAudioPlayer] = [:]
    private var track: Track = .home

    static let musicVolume: Float = 0.28
    private static let musicKey = "musicOn"

    /// Whether background music plays. Remembered between launches; on by default.
    var musicOn: Bool {
        get { UserDefaults.standard.object(forKey: Self.musicKey) as? Bool ?? true }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.musicKey)
            newValue ? startMusic() : music.values.forEach { $0.pause() }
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

    /// Plays a random clip of `kind` and returns its length (0 if nothing played).
    /// `minGap` drops plays that come too quickly after the last one of the same kind.
    @discardableResult
    func play(_ kind: Kind, volume: Float = 1, minGap: TimeInterval = 0) -> TimeInterval {
        if minGap > 0, let last = lastPlayed[kind], Date().timeIntervalSince(last) < minGap { return 0 }
        guard let url = clips[kind.rawValue]?.randomElement(),
              let player = try? AVAudioPlayer(contentsOf: url) else { return 0 }
        lastPlayed[kind] = Date()
        player.volume = Self.muted ? 0 : volume
        playing.removeAll { !$0.isPlaying }
        playing.append(player)
        player.play()
        return player.duration
    }

    /// A trick's sound from the catalog; nothing if it has none.
    func play(named kind: String?, volume: Float = 1) {
        guard let kind = Kind(rawValue: kind ?? "") else { return }
        play(kind, volume: volume)
    }

    /// Piano notes (`piano_C4.wav` ... `piano_B5.wav`, from `tools/piano_notes.py`), loaded ahead so a key
    /// sounds the instant it's touched. Two players per note so a quick repeat doesn't cut itself off.
    private var notes: [String: [AVAudioPlayer]] = [:]
    private var noteTurn: [String: Int] = [:]

    func preloadPiano() {
        for n in Song.keys where notes[n] == nil {
            guard let url = Bundle.main.url(forResource: "piano_\(n)", withExtension: "wav") else { continue }
            notes[n] = (0..<2).compactMap { _ in
                let p = try? AVAudioPlayer(contentsOf: url)
                p?.prepareToPlay()
                return p
            }
        }
    }

    func playNote(_ note: String) {
        if notes[note] == nil { preloadPiano() }
        guard let players = notes[note], !players.isEmpty else { return }
        let i = (noteTurn[note] ?? 0) % players.count
        noteTurn[note] = i + 1
        let p = players[i]
        p.volume = Self.muted ? 0 : 0.9
        p.currentTime = 0
        p.play()
    }

    /// Music fades right down while the piano is out, so you can hear yourself play.
    func hush(_ on: Bool) {
        hushed = on
        guard musicOn, !Self.muted else { return }
        music[track]?.setVolume(on ? 0 : Self.musicVolume, fadeDuration: 0.5)
    }

    /// Loops a sound until `stopLoop` (e.g. purring while held).
    func startLoop(_ kind: Kind, volume: Float = 1) {
        guard loops[kind] == nil, let url = clips[kind.rawValue]?.first,
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = Self.muted ? 0 : volume
        loops[kind] = player
        player.play()
    }

    func stopLoop(_ kind: Kind) {
        loops[kind]?.stop()
        loops[kind] = nil
    }

    private func player(for t: Track) -> AVAudioPlayer? {
        if let p = music[t] { return p }
        guard let url = Self.bundled(t.rawValue), let p = try? AVAudioPlayer(contentsOf: url) else { return nil }
        p.numberOfLoops = -1
        p.volume = 0
        music[t] = p
        return p
    }

    /// Turns the music down while the pet talks, then back up.
    func duck(for seconds: TimeInterval) {
        guard musicOn, !hushed, let p = music[track] else { return }
        duckUntil = Date().addingTimeInterval(seconds)
        p.setVolume(Self.musicVolume * 0.35, fadeDuration: 0.15)
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            guard let self, Date() >= self.duckUntil, self.musicOn, !self.hushed else { return }
            self.music[self.track]?.setVolume(Self.musicVolume, fadeDuration: 0.5)
        }
    }
    private var duckUntil = Date.distantPast
    private var hushed = false

    /// Starts the current track if music is switched on.
    func startMusic() {
        guard musicOn, !Self.muted, let p = player(for: track) else { return }
        if !p.isPlaying { p.currentTime = 0; p.play() }
        p.setVolume(Self.musicVolume, fadeDuration: 0.6)
    }

    /// Crossfades to another track. The new track starts from the top.
    func switchMusic(to t: Track) {
        guard t != track else { return }
        let oldTrack = track
        let old = music[oldTrack]
        track = t
        old?.setVolume(0, fadeDuration: 0.6)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) { [weak self] in
            guard let self, self.track != oldTrack else { return }
            old?.stop()
        }
        startMusic()
    }
}
