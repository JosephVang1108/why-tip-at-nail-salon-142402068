import Foundation

/// The big picture-buttons on the home screen. Kept short so a 7-year-old can
/// pick one without reading much.
enum VideoCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case gaming
    case unboxing
    case art
    case science
    case animals
    case cooking
    case sports
    case music
    case learning
    case funny

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .gaming: return "🎮"
        case .unboxing: return "📦"
        case .art: return "🎨"
        case .science: return "🔬"
        case .animals: return "🐶"
        case .cooking: return "🍪"
        case .sports: return "⚽️"
        case .music: return "🎵"
        case .learning: return "📚"
        case .funny: return "🤪"
        }
    }

    var label: String {
        switch self {
        case .gaming: return "Gaming"
        case .unboxing: return "Unboxing"
        case .art: return "Art"
        case .science: return "Science"
        case .animals: return "Animals"
        case .cooking: return "Cooking"
        case .sports: return "Sports"
        case .music: return "Music"
        case .learning: return "Learning"
        case .funny: return "Funny"
        }
    }

    /// Shown as the text field placeholder so the kid knows what to type.
    var prompt: String {
        switch self {
        case .gaming: return "Which game? What happened?"
        case .unboxing: return "What did you open?"
        case .art: return "What did you make?"
        case .science: return "What did you try?"
        case .animals: return "Which animal? What did it do?"
        case .cooking: return "What did you cook?"
        case .sports: return "Which sport? What happened?"
        case .music: return "What did you play or sing?"
        case .learning: return "What are you teaching?"
        case .funny: return "What was funny?"
        }
    }

    /// Extra steering handed to the model for this category.
    var guidance: String {
        switch self {
        case .gaming:
            return "Gaming video. Name the game if it is mentioned. Viewers search by game name plus what happened."
        case .unboxing:
            return "Unboxing video. Name the product if mentioned. Viewers search by product name plus \"unboxing\"."
        case .art:
            return "Art or craft video. Viewers search by what was made plus \"how to make\" or \"DIY\"."
        case .science:
            return "Science experiment video. Viewers search by the experiment name plus \"experiment\"."
        case .animals:
            return "Animal or pet video. Viewers search by animal type plus what it did."
        case .cooking:
            return "Cooking or baking video. Viewers search by the recipe name plus \"recipe\" or \"easy\"."
        case .sports:
            return "Sports video. Viewers search by the sport plus the trick, drill, or game moment."
        case .music:
            return "Music video. Viewers search by song or instrument plus \"cover\" or \"playing\"."
        case .learning:
            return "Educational video. Viewers search by the topic plus \"explained\" or \"for kids\"."
        case .funny:
            return "Comedy or general fun video. Lean on the specific funny thing that happened, not generic words like \"funny moments\"."
        }
    }
}
