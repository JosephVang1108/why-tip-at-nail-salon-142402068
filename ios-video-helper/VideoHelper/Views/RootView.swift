import SwiftUI

enum Route: Hashable {
    case describe(VideoCategory)
    case results(SavedVideo)
    case history
}

struct RootView: View {
    @State private var path: [Route] = []
    @State private var showingGate = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(
                onPick: { path.append(.describe($0)) },
                onHistory: { path.append(.history) },
                onParent: { showingGate = true }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .describe(let category):
                    DescribeView(category: category) { saved in
                        path.append(.results(saved))
                    }
                case .results(let saved):
                    ResultsView(saved: saved, onDone: { path.removeAll() })
                case .history:
                    HistoryView { saved in path.append(.results(saved)) }
                }
            }
        }
        .sheet(isPresented: $showingGate) {
            ParentGateView {
                showingGate = false
                // Let the gate finish dismissing before the settings sheet opens.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    showingSettings = true
                }
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}
