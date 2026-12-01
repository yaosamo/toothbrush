import Foundation
import Testing
@testable import BrushWatch

@MainActor
struct ProfileStoreTests {
    func tempDir() -> URL {
        let d = FileManager.default.temporaryDirectory.appendingPathComponent("bw-profiles-\(UUID())", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    @Test func oldSingleSaveBecomesPlayerOne() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        try Data(#"{"version": 3, "brushCount": 7, "unlocked": ["loc_bathroom"]}"#.utf8)
            .write(to: dir.appendingPathComponent("game.json"))
        let p = ProfileStore(directory: dir, rules: .standard)
        #expect(p.profiles.count == 1)
        #expect(p.current.name == "Player 1")
        #expect(p.store.state.brushCount == 7)
        #expect(!FileManager.default.fileExists(atPath: dir.appendingPathComponent("game.json").path))
    }

    @Test func playersHaveSeparateProgressAndTheChoiceIsRemembered() {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let p = ProfileStore(directory: dir, rules: .standard)
        let first = p.current
        p.store.completeBrushing()
        p.store.completeBrushing()
        let mia = p.add(name: "  Mia  ")
        #expect(p.current.name == "Mia")
        #expect(p.store.state.brushCount == 0, "new player starts fresh")
        p.store.completeBrushing()
        #expect(p.brushCount(of: first.id) == 2)
        #expect(p.brushCount(of: mia.id) == 1)

        // Relaunch: still Mia, both saves intact.
        let again = ProfileStore(directory: dir, rules: .standard)
        #expect(again.current.id == mia.id)
        #expect(again.store.state.brushCount == 1)
        again.switchTo(first.id)
        #expect(again.store.state.brushCount == 2)
        #expect(again.profiles.map(\.color).count == 2)
        #expect(Set(again.profiles.map(\.color)).count == 2, "players get different colors")
    }

    @Test func renameAndDelete() {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let p = ProfileStore(directory: dir, rules: .standard)
        let only = p.current
        p.delete(only.id)
        #expect(p.profiles.count == 1, "the last player can't be deleted")
        p.rename(only.id, to: "Leo")
        #expect(p.current.name == "Leo")
        p.rename(only.id, to: "   ")
        #expect(p.current.name == "Leo", "blank names are ignored")
        let kai = p.add(name: "Kai")
        p.delete(kai.id)
        #expect(p.profiles.map(\.name) == ["Leo"])
        #expect(p.current.id == only.id, "deleting the current player switches to another")
        #expect(p.add(name: "").name == "Player 2")
    }
}
