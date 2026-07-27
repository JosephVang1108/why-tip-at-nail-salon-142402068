import SwiftUI

struct DescribeView: View {
    @EnvironmentObject private var settings: Settings
    @EnvironmentObject private var history: HistoryStore

    let category: VideoCategory
    let onFinished: (SavedVideo) -> Void

    @State private var idea = ""
    @State private var isWorking = false
    @State private var errorMessage: String?
    @State private var privacyWarning: PrivacyCheck.Warning?
    @FocusState private var focused: Bool

    private var canSubmit: Bool {
        idea.trimmingCharacters(in: .whitespacesAndNewlines).count >= 3 && !isWorking
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(category.emoji)
                        .font(.system(size: 60))
                    Text("Tell me about it")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                    Text(category.prompt)
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 8)

                TextEditor(text: $idea)
                    .font(.system(size: 22, weight: .medium, design: .rounded))
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 170)
                    .padding(12)
                    .background(
                        Theme.card,
                        in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    )
                    .focused($focused)
                    .overlay(alignment: .topLeading) {
                        if idea.isEmpty {
                            Text("Type here, or tap the microphone on the keyboard and just say it.")
                                .font(.system(size: 20, design: .rounded))
                                .foregroundStyle(.tertiary)
                                .padding(20)
                                .allowsHitTesting(false)
                        }
                    }

                Button {
                    focused = false
                    submit()
                } label: {
                    if isWorking {
                        HStack(spacing: 12) {
                            ProgressView().tint(.white)
                            Text("Thinking…")
                        }
                    } else {
                        Text("✨ Make My Words")
                    }
                }
                .buttonStyle(BigButtonStyle())
                .disabled(!canSubmit)
                .opacity(canSubmit ? 1 : 0.5)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundStyle(.red)
                        .cardBackground()
                }
            }
            .padding(20)
        }
        .background(Theme.canvas)
        .navigationTitle(category.label)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focused = true }
        .alert(
            "Check this first",
            isPresented: Binding(
                get: { privacyWarning != nil },
                set: { if !$0 { privacyWarning = nil } }
            ),
            presenting: privacyWarning
        ) { _ in
            Button("Let me fix it", role: .cancel) { focused = true }
            Button("Send it anyway") { generate() }
        } message: { warning in
            Text("This looks like it has \(warning.reason) in it. Personal details shouldn't go in a public video description — ask a grown-up before sending it.")
        }
    }

    private func submit() {
        errorMessage = nil

        if let warning = PrivacyCheck.inspect(idea) {
            privacyWarning = warning
            return
        }
        generate()
    }

    private func generate() {
        privacyWarning = nil
        isWorking = true

        let client = AnthropicClient(
            apiKey: settings.apiKey,
            quality: settings.quality,
            kidName: settings.kidName,
            channelName: settings.channelName,
            signOff: settings.signOff
        )
        let text = idea.trimmingCharacters(in: .whitespacesAndNewlines)

        Task {
            do {
                let pack = try await client.makePack(category: category, idea: text)
                let saved = SavedVideo(category: category, idea: text, pack: pack)
                history.add(saved)
                isWorking = false
                onFinished(saved)
            } catch {
                isWorking = false
                errorMessage = (error as? LocalizedError)?.errorDescription
                    ?? error.localizedDescription
            }
        }
    }
}
