import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: Settings
    @EnvironmentObject private var history: HistoryStore

    @State private var keyField = ""
    @State private var showKey = false
    @State private var confirmClear = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        if showKey {
                            TextField("sk-ant-…", text: $keyField)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        } else {
                            SecureField("sk-ant-…", text: $keyField)
                        }
                        Button {
                            showKey.toggle()
                        } label: {
                            Image(systemName: showKey ? "eye.slash" : "eye")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                    }

                    Button("Save key") {
                        settings.saveKey(keyField)
                    }
                    .disabled(keyField.trimmingCharacters(in: .whitespaces).isEmpty)

                    if settings.hasKey {
                        Button("Remove key", role: .destructive) {
                            settings.saveKey("")
                            keyField = ""
                        }
                    }
                } header: {
                    Text("Anthropic API key")
                } footer: {
                    Text("Get one at console.anthropic.com. It's stored in the iOS keychain on this device and sent only to api.anthropic.com. Each video costs roughly a fraction of a cent — set a spend limit in the console if you want a hard ceiling.")
                }

                Section {
                    Picker("Quality", selection: $settings.quality) {
                        ForEach(Quality.allCases) { quality in
                            Text(quality.label).tag(quality)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Speed")
                } footer: {
                    Text("Quick is a few seconds and cheaper. Best thinks harder — worth it when the description is vague.")
                }

                Section {
                    TextField("First name only", text: $settings.kidName)
                    TextField("Channel name", text: $settings.channelName)
                    TextField("Sign-off line (optional)", text: $settings.signOff)
                } header: {
                    Text("About the channel")
                } footer: {
                    Text("Only a first name — never a last name, school, or town. The sign-off is added to the end of every description, e.g. \"Thanks for watching!\"")
                }

                Section {
                    Button("Delete all saved videos", role: .destructive) {
                        confirmClear = true
                    }
                    .disabled(history.items.isEmpty)
                }

                Section {
                    Text("Videos featuring a child under 13 must be marked **Made for Kids** when you upload. YouTube turns off comments and personalised ads on those videos, so the descriptions this app writes never ask viewers to comment. A YouTube account also requires an adult — upload from yours, not a child's.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Before you upload")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear { keyField = settings.apiKey }
            .confirmationDialog(
                "Delete all saved videos?",
                isPresented: $confirmClear,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) { history.removeAll() }
                Button("Keep them", role: .cancel) {}
            }
        }
    }
}
