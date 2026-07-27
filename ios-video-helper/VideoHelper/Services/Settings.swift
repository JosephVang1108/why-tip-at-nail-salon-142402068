import Foundation

/// How hard the model works on each request. Both run the same model — this
/// only trades latency and cost against how much it thinks first.
enum Quality: String, CaseIterable, Codable, Identifiable, Hashable {
    case quick   // effort: low  — a couple of seconds
    case best    // effort: high — slower, better on vague descriptions

    var id: String { rawValue }

    var effort: String {
        switch self {
        case .quick: return "low"
        case .best: return "high"
        }
    }

    var label: String {
        switch self {
        case .quick: return "Quick"
        case .best: return "Best"
        }
    }
}

/// Parent-controlled settings. Everything here lives behind the parent gate.
///
/// Plain `@Published` backed by `UserDefaults` rather than `@AppStorage` —
/// `@AppStorage` is a `DynamicProperty` meant for views, and inside an
/// `ObservableObject` it stores fine but never fires `objectWillChange`.
@MainActor
final class Settings: ObservableObject {
    private enum Key {
        static let kidName = "kidName"
        static let channelName = "channelName"
        static let signOff = "signOff"
        static let quality = "quality"
    }

    @Published var apiKey: String
    @Published var kidName: String { didSet { defaults.set(kidName, forKey: Key.kidName) } }
    @Published var channelName: String { didSet { defaults.set(channelName, forKey: Key.channelName) } }
    @Published var signOff: String { didSet { defaults.set(signOff, forKey: Key.signOff) } }
    @Published var quality: Quality { didSet { defaults.set(quality.rawValue, forKey: Key.quality) } }

    private let defaults = UserDefaults.standard

    var hasKey: Bool { !apiKey.isEmpty }

    init() {
        apiKey = KeychainStore.load() ?? ""
        kidName = defaults.string(forKey: Key.kidName) ?? ""
        channelName = defaults.string(forKey: Key.channelName) ?? ""
        signOff = defaults.string(forKey: Key.signOff) ?? ""
        quality = defaults.string(forKey: Key.quality).flatMap(Quality.init(rawValue:)) ?? .quick
    }

    func saveKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        apiKey = trimmed
        if trimmed.isEmpty {
            KeychainStore.clear()
        } else {
            KeychainStore.save(trimmed)
        }
    }
}
