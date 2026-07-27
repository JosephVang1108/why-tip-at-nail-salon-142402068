import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var settings: Settings
    @EnvironmentObject private var history: HistoryStore

    let onPick: (VideoCategory) -> Void
    let onHistory: () -> Void
    let onParent: () -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                header

                if !settings.hasKey {
                    setupNotice
                }

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(VideoCategory.allCases) { category in
                        Button { onPick(category) } label: {
                            VStack(spacing: 8) {
                                Text(category.emoji)
                                    .font(.system(size: 46))
                                Text(category.label)
                                    .font(.system(size: 19, weight: .bold, design: .rounded))
                                    .foregroundStyle(Theme.ink)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 22)
                            .background(
                                Theme.accentSoft,
                                in: RoundedRectangle(cornerRadius: Theme.tileCorner, style: .continuous)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(category.label)
                    }
                }

                if !history.items.isEmpty {
                    Button {
                        onHistory()
                    } label: {
                        Label("My Videos (\(history.items.count))", systemImage: "folder.fill")
                    }
                    .buttonStyle(BigButtonStyle(tint: Theme.sunny, textColor: Theme.ink))
                }
            }
            .padding(20)
        }
        .background(Theme.canvas)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onParent) {
                    Image(systemName: "gearshape.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Grown-up settings")
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("What kind of video?")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Tap a picture to start")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var setupNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Almost ready")
                .font(.system(size: 20, weight: .bold, design: .rounded))
            Text("A grown-up needs to add an API key in Settings (the gear at the top) before this can make words for you.")
                .font(.system(size: 16, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .cardBackground()
    }
}
