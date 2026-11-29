import Foundation

/// Saves the game as JSON in Application Support. Writes are atomic, so a crash mid-save keeps the old file.
struct Persistence {
    let url: URL

    static let standard: Persistence = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BrushWatch", isDirectory: true)
        return Persistence(url: dir.appendingPathComponent("game.json"))
    }()

    func load() -> GameState? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try JSONDecoder().decode(GameState.self, from: data)
        } catch {
            // Keep the unreadable file for debugging instead of silently overwriting it.
            try? FileManager.default.moveItem(at: url, to: url.appendingPathExtension("corrupt"))
            return nil
        }
    }

    func save(_ state: GameState) {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(state).write(to: url, options: .atomic)
        } catch {
            print("Save failed: \(error)")
        }
    }

    func delete() { try? FileManager.default.removeItem(at: url) }
}
