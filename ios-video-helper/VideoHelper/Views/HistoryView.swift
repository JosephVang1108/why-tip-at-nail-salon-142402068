import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var history: HistoryStore
    let onOpen: (SavedVideo) -> Void

    var body: some View {
        List {
            ForEach(history.items) { item in
                Button {
                    onOpen(item)
                } label: {
                    HStack(spacing: 14) {
                        Text(item.category.emoji)
                            .font(.system(size: 34))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.pack.titles.first ?? item.idea)
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.ink)
                                .lineLimit(2)
                            Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
            .onDelete { history.delete(at: $0) }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("My Videos")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if history.items.isEmpty {
                ContentUnavailableView(
                    "Nothing saved yet",
                    systemImage: "film",
                    description: Text("Videos you make will show up here.")
                )
            }
        }
    }
}
