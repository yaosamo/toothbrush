import Foundation
import Observation

/// One child playing on this device: their own pet, streak, inventory and unlocks.
struct Profile: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    /// Avatar background color (hex).
    var color: String
    var createdAt = Date()
}

/// The players on this device and which one is playing. Each player's game is saved in its own file
/// (`players/<id>.json`); the list and the current player in `profiles.json`. The Sonicare pairing and
/// music setting are shared by everyone on the device.
@MainActor
@Observable
final class ProfileStore {
    private(set) var profiles: [Profile]
    private(set) var currentID: UUID
    /// The current player's game.
    private(set) var store: GameStore

    @ObservationIgnored private let directory: URL?
    @ObservationIgnored private let rules: Rules
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let inMemoryStore: (() -> GameStore)?

    static let colors = ["9AD8F2", "FFB3C7", "9AF0B0", "F5D88A", "C8B8FF", "FFB27A"]

    static let standardDirectory: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("BrushWatch", isDirectory: true)

    private struct File: Codable {
        var profiles: [Profile]
        var currentID: UUID
    }

    /// Saved profiles in `directory`. A save from before profiles existed (`game.json`) becomes "Player 1".
    init(directory: URL? = ProfileStore.standardDirectory, rules: Rules = .current, now: @escaping () -> Date = Date.init) {
        self.directory = directory
        self.rules = rules
        self.now = now
        inMemoryStore = nil
        let loaded = directory.flatMap(Self.load)
        let first = Profile(name: "Player 1", color: Self.colors[0])
        let list = loaded?.profiles ?? [first]
        var id = loaded?.currentID ?? first.id
        if !list.contains(where: { $0.id == id }) { id = list[0].id }
        if loaded == nil, let directory { Self.adoptLegacySave(in: directory, for: first) }
        profiles = list
        currentID = id
        store = GameStore(rules: rules, persistence: directory.map { Self.persistence($0, id) }, now: now)
        save()
    }

    /// One in-memory player with a given game (UI tests). Nothing is saved.
    init(inMemory make: @escaping () -> GameStore) {
        directory = nil
        rules = .current
        now = Date.init
        inMemoryStore = make
        let p = Profile(name: "Player 1", color: Self.colors[0])
        profiles = [p]
        currentID = p.id
        store = make()
    }

    var current: Profile { profiles.first { $0.id == currentID } ?? profiles[0] }

    // MARK: Changing players

    func switchTo(_ id: UUID) {
        guard id != currentID, profiles.contains(where: { $0.id == id }) else { return }
        currentID = id
        store = makeStore(for: id)
        save()
    }

    /// Adds a player and switches to them. Blank names become "Player N".
    @discardableResult
    func add(name: String) -> Profile {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = Profile(name: trimmed.isEmpty ? "Player \(profiles.count + 1)" : String(trimmed.prefix(16)),
                        color: Self.colors[profiles.count % Self.colors.count], createdAt: now())
        profiles.append(p)
        currentID = p.id
        store = makeStore(for: p.id)
        save()
        return p
    }

    func rename(_ id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let i = profiles.firstIndex(where: { $0.id == id }) else { return }
        profiles[i].name = String(trimmed.prefix(16))
        save()
    }

    /// Deletes a player and their game. The last player can't be deleted.
    func delete(_ id: UUID) {
        guard profiles.count > 1, let i = profiles.firstIndex(where: { $0.id == id }) else { return }
        profiles.remove(at: i)
        if let directory { try? FileManager.default.removeItem(at: Self.persistence(directory, id).url) }
        if currentID == id {
            currentID = profiles[0].id
            store = makeStore(for: currentID)
        }
        save()
    }

    /// A player's streak, read from their save (the current player's from memory).
    func brushCount(of id: UUID) -> Int {
        if id == currentID { return store.state.brushCount }
        guard let directory else { return 0 }
        return Self.persistence(directory, id).load()?.brushCount ?? 0
    }

    // MARK: Files

    private func makeStore(for id: UUID) -> GameStore {
        if let inMemoryStore { return inMemoryStore() }
        return GameStore(rules: rules, persistence: directory.map { Self.persistence($0, id) }, now: now)
    }

    static func persistence(_ dir: URL, _ id: UUID) -> Persistence {
        Persistence(url: dir.appendingPathComponent("players", isDirectory: true).appendingPathComponent("\(id.uuidString).json"))
    }

    private static func load(_ dir: URL) -> File? {
        guard let data = try? Data(contentsOf: dir.appendingPathComponent("profiles.json")) else { return nil }
        return try? JSONDecoder().decode(File.self, from: data)
    }

    private func save() {
        guard let directory else { return }
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try JSONEncoder().encode(File(profiles: profiles, currentID: currentID))
                .write(to: directory.appendingPathComponent("profiles.json"), options: .atomic)
        } catch {
            print("Saving profiles failed: \(error)")
        }
    }

    /// Moves the single-player save into the first profile.
    private static func adoptLegacySave(in dir: URL, for profile: Profile) {
        let legacy = dir.appendingPathComponent("game.json")
        let target = persistence(dir, profile.id).url
        guard FileManager.default.fileExists(atPath: legacy.path) else { return }
        try? FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? FileManager.default.moveItem(at: legacy, to: target)
    }
}
