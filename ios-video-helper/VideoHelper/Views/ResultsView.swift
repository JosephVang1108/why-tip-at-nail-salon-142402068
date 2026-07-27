import SwiftUI
import UIKit

struct ResultsView: View {
    let saved: SavedVideo
    var onDone: (() -> Void)?

    @State private var chosenTitle: String?

    private var pack: VideoPack { saved.pack }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                section("Pick a title", subtitle: "Tap the one you like to copy it") {
                    VStack(spacing: 10) {
                        ForEach(Array(pack.titles.enumerated()), id: \.offset) { index, title in
                            TitleRow(
                                title: title,
                                isBest: index == 0,
                                isChosen: chosenTitle == title
                            ) {
                                copy(title)
                                chosenTitle = title
                            }
                        }
                    }
                }

                section("Description", subtitle: "Tap to copy the whole thing") {
                    CopyCard(text: pack.description)
                }

                section("Tags", subtitle: "Paste into the tags box") {
                    CopyCard(text: pack.tagLine)
                }

                section("Hashtags", subtitle: nil) {
                    CopyCard(text: pack.hashtagLine)
                }

                section("Thumbnail words", subtitle: "Put these big on the picture") {
                    CopyCard(text: pack.thumbnailText, emphasised: true)
                }

                if let onDone {
                    Button("Done") { onDone() }
                        .buttonStyle(BigButtonStyle(tint: Theme.sunny, textColor: Theme.ink))
                        .padding(.top, 4)
                }
            }
            .padding(20)
        }
        .background(Theme.canvas)
        .navigationTitle(saved.category.label)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func section<Content: View>(
        _ title: String,
        subtitle: String?,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.ink)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            content()
        }
    }

    private func copy(_ text: String) {
        UIPasteboard.general.string = text
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

private struct TitleRow: View {
    let title: String
    let isBest: Bool
    let isChosen: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    if isBest {
                        Text("BEST PICK")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(Theme.accent)
                    }
                    Text(title)
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Text("\(title.count) characters")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(.tertiary)
                }
                Spacer(minLength: 8)
                Image(systemName: isChosen ? "checkmark.circle.fill" : "doc.on.doc")
                    .font(.system(size: 22))
                    .foregroundStyle(isChosen ? .green : Theme.accent)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isBest ? Theme.accentSoft : Theme.card,
                in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }
}

struct CopyCard: View {
    let text: String
    var emphasised: Bool = false

    @State private var copied = false

    var body: some View {
        Button {
            UIPasteboard.general.string = text
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { copied = false }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                Text(text)
                    .font(.system(
                        size: emphasised ? 30 : 17,
                        weight: emphasised ? .heavy : .regular,
                        design: .rounded
                    ))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc")
                    Text(copied ? "Copied!" : "Tap to copy")
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(copied ? .green : Theme.accent)
            }
            .cardBackground()
        }
        .buttonStyle(.plain)
    }
}
