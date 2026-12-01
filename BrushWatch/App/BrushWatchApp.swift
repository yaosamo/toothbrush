import SwiftUI

@main
struct BrushWatchApp: App {
    /// The players on this device; the current one's game drives the app.
    @State private var profiles = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        ? ProfileStore(inMemory: { GameStore.forUITests() })
        : ProfileStore()
    @StateObject private var ble = BLEManager()

    init() { _ = PixelFont.name }  // registers the font before the first view draws

    var body: some Scene {
        WindowGroup {
            HomeView()
                // A fresh home screen for each player.
                .id(profiles.currentID)
                .environment(profiles.store)
                .environment(profiles)
                .environmentObject(ble)
                .onAppear {
                    // Background music (not during UI tests).
                    if !ProcessInfo.processInfo.arguments.contains("-uiTesting") { Sounds.shared.startMusic() }
                }
                .font(.pixel(16))
        }
    }
}
