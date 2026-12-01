import SwiftUI

@main
struct BrushWatchApp: App {
    @State private var store = ProcessInfo.processInfo.arguments.contains("-uiTesting") ? GameStore.forUITests() : GameStore()
    @StateObject private var ble = BLEManager()

    init() { _ = PixelFont.name }  // registers the font before the first view draws

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .environmentObject(ble)
                .onAppear {
                    // Background music (not during UI tests).
                    if !ProcessInfo.processInfo.arguments.contains("-uiTesting") { Sounds.shared.startMusic() }
                }
                .font(.pixel(16))
        }
    }
}
