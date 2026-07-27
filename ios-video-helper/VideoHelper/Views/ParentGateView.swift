import SwiftUI

/// Keeps a 7-year-old out of the API key and billing settings. Not real
/// security — it's the standard kids-app speed bump.
struct ParentGateView: View {
    @Environment(\.dismiss) private var dismiss
    let onPass: () -> Void

    @State private var left = Int.random(in: 12...19)
    @State private var right = Int.random(in: 6...9)
    @State private var answer = ""
    @State private var wrong = false
    @FocusState private var focused: Bool

    private var expected: Int { left * right }

    var body: some View {
        NavigationStack {
            VStack(spacing: 26) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.accent)

                Text("Grown-ups only")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))

                Text("Solve this to continue")
                    .font(.system(size: 16, design: .rounded))
                    .foregroundStyle(.secondary)

                Text("\(left) × \(right) = ?")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()

                TextField("Answer", text: $answer)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .padding(16)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .focused($focused)

                if wrong {
                    Text("Not quite. Try again.")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(.red)
                }

                Button("Continue") { check() }
                    .buttonStyle(BigButtonStyle())

                Spacer()
            }
            .padding(24)
            .background(Theme.canvas)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { focused = true }
        }
    }

    private func check() {
        guard Int(answer.trimmingCharacters(in: .whitespaces)) == expected else {
            wrong = true
            answer = ""
            left = Int.random(in: 12...19)
            right = Int.random(in: 6...9)
            return
        }
        onPass()
    }
}
