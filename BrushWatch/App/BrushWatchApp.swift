import SwiftUI

@main
struct BrushWatchApp: App {
    @State private var store = ProcessInfo.processInfo.arguments.contains("-uiTesting") ? GameStore.forUITests() : GameStore()

    init() { _ = PixelFont.name }  // registers the font before the first view draws

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .font(.pixel(16))
        }
    }
}
