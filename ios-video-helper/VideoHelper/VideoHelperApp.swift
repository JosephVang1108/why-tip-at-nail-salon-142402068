import SwiftUI

@main
struct VideoHelperApp: App {
    @StateObject private var settings = Settings()
    @StateObject private var history = HistoryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(history)
                .tint(Theme.accent)
        }
    }
}
