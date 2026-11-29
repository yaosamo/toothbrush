import SwiftUI

@main
struct BrushWatchApp: App {
    @State private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            HomeView().environment(store)
        }
    }
}
