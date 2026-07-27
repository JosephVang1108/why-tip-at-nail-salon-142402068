import Foundation

/// Everything the model returns for one video. The JSON schema in
/// `AnthropicClient` is the wire contract for this type — if you add a field
/// here, add it to the schema too or decoding will fail.
struct VideoPack: Codable, Hashable {
    var titles: [String]
    var description: String
    var tags: [String]
    var hashtags: [String]
    var thumbnailText: String

    enum CodingKeys: String, CodingKey {
        case titles
        case description
        case tags
        case hashtags
        case thumbnailText = "thumbnail_text"
    }

    /// Tags joined the way YouTube's tag box wants them.
    var tagLine: String { tags.joined(separator: ", ") }

    var hashtagLine: String { hashtags.joined(separator: " ") }
}

/// One saved video, shown in the history list.
/// `Hashable` because `Route` carries one as a `NavigationStack` path value.
struct SavedVideo: Codable, Identifiable, Hashable {
    let id: UUID
    let createdAt: Date
    let category: VideoCategory
    let idea: String
    var pack: VideoPack

    init(id: UUID = UUID(),
         createdAt: Date = Date(),
         category: VideoCategory,
         idea: String,
         pack: VideoPack) {
        self.id = id
        self.createdAt = createdAt
        self.category = category
        self.idea = idea
        self.pack = pack
    }
}
