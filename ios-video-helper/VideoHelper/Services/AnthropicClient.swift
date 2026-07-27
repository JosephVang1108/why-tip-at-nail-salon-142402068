import Foundation

enum AnthropicError: LocalizedError {
    case missingKey
    case badKey
    case rateLimited(retryAfter: Int?)
    case refused(String?)
    case overloaded
    case server(Int, String)
    case badResponse(String)
    case offline

    var errorDescription: String? {
        switch self {
        case .missingKey:
            return "No API key yet. A grown-up needs to add one in Settings."
        case .badKey:
            return "That API key didn't work. Check it in Settings."
        case .rateLimited(let retryAfter):
            if let seconds = retryAfter {
                return "Too many requests right now. Try again in about \(seconds) seconds."
            }
            return "Too many requests right now. Wait a minute and try again."
        case .refused(let explanation):
            return explanation ?? "Claude didn't want to answer that one. Try describing the video differently."
        case .overloaded:
            return "Claude is busy right now. Try again in a moment."
        case .server(let status, let message):
            return "Something went wrong (\(status)). \(message)"
        case .badResponse(let detail):
            return "Got an answer we couldn't read. \(detail)"
        case .offline:
            return "No internet connection. Check the Wi-Fi and try again."
        }
    }
}

/// Talks to the Claude Messages API directly from the device.
///
/// Structured output is done with `output_config.format` (a JSON schema) rather
/// than a tool call — the model is constrained to emit exactly the shape of
/// `VideoPack`, so there's no parsing guesswork and no tool-result round trip.
struct AnthropicClient {

    /// Claude Opus 5. Thinking is on by default on this model, which is what we
    /// want: with thinking disabled it sometimes writes structured output into
    /// plain text instead. `effort` is the cost/latency dial instead.
    private static let model = "claude-opus-5"
    private static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    let apiKey: String
    let quality: Quality
    let kidName: String
    let channelName: String
    let signOff: String

    // MARK: - Public

    func makePack(category: VideoCategory, idea: String) async throws -> VideoPack {
        guard !apiKey.isEmpty else { throw AnthropicError.missingKey }

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        // Server-side fallback: if a safety classifier declines the request,
        // the API re-runs it on another model in the same call instead of
        // handing us a refusal.
        request.setValue("server-side-fallback-2026-07-01", forHTTPHeaderField: "anthropic-beta")
        request.httpBody = try JSONSerialization.data(
            withJSONObject: body(category: category, idea: idea)
        )

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let error as URLError where error.code == .notConnectedToInternet
                                        || error.code == .networkConnectionLost {
            throw AnthropicError.offline
        }

        guard let http = response as? HTTPURLResponse else {
            throw AnthropicError.badResponse("No HTTP response.")
        }

        guard (200...299).contains(http.statusCode) else {
            throw Self.error(status: http.statusCode, headers: http, data: data)
        }

        let envelope = try Self.decodeEnvelope(data)

        // A refusal arrives as a normal 200 with an empty or partial content
        // array, so this has to be checked before reading content.
        if envelope.stopReason == "refusal" {
            throw AnthropicError.refused(envelope.stopDetails?.explanation)
        }

        guard let text = envelope.content.first(where: { $0.type == "text" })?.text,
              let json = text.data(using: .utf8)
        else {
            throw AnthropicError.badResponse("No text block in the response.")
        }

        do {
            return try JSONDecoder().decode(VideoPack.self, from: json)
        } catch {
            throw AnthropicError.badResponse("Response didn't match the expected shape.")
        }
    }

    // MARK: - Request body

    private func body(category: VideoCategory, idea: String) -> [String: Any] {
        [
            "model": Self.model,
            // Generous ceiling: max_tokens caps thinking *and* the answer
            // together, and a tight limit truncates mid-JSON.
            "max_tokens": 16000,
            "system": systemPrompt(category: category),
            "messages": [
                ["role": "user", "content": userPrompt(category: category, idea: idea)]
            ],
            "output_config": [
                "effort": quality.effort,
                "format": [
                    "type": "json_schema",
                    "schema": Self.schema,
                ],
            ],
            "fallbacks": "default",
        ]
    }

    /// Mirrors `VideoPack`. Item counts are stated in the prompt, not the
    /// schema — array-length constraints aren't part of the supported subset.
    private static let schema: [String: Any] = [
        "type": "object",
        "properties": [
            "titles": [
                "type": "array",
                "items": ["type": "string"],
                "description": "Exactly 5 title options, best first.",
            ],
            "description": [
                "type": "string",
                "description": "The full YouTube description, ready to paste.",
            ],
            "tags": [
                "type": "array",
                "items": ["type": "string"],
                "description": "10 to 15 lowercase tags.",
            ],
            "hashtags": [
                "type": "array",
                "items": ["type": "string"],
                "description": "3 to 5 hashtags, each starting with #.",
            ],
            "thumbnail_text": [
                "type": "string",
                "description": "Four words or fewer to put on the thumbnail.",
            ],
        ],
        "required": ["titles", "description", "tags", "hashtags", "thumbnail_text"],
        "additionalProperties": false,
    ]

    // MARK: - Prompts

    private func systemPrompt(category: VideoCategory) -> String {
        var lines: [String] = []

        lines.append("""
        You write YouTube titles, descriptions, tags, and hashtags for videos made by a 7-year-old child, uploaded by their parent. Your output is pasted straight into YouTube, so it must be ready to use with no editing.

        SAFETY — these are absolute:
        - Never include the child's last name, school, team name, street, city, neighbourhood, phone number, email, or any other detail that could identify where they are. If the description you were given contains any of that, leave it out silently.
        - Never invite viewers to contact, meet, message, or find the child.
        - Do not ask viewers to comment. Comments are turned off on videos marked "Made for Kids."
        - Keep every word appropriate for a young child's channel.

        HONESTY:
        - The title must describe what is actually in the video. No bait, no fake drama, no "you won't believe", no invented stakes, no claims about giveaways or prizes.
        - No ALL-CAPS words, no strings of exclamation marks, no clickbait emoji spam.

        OPTIMISATION — what actually works:
        - Titles: 5 options, each 60 characters or fewer, with the main search words at the front. Vary the angle across the five (plain descriptive, question, how-to, reaction, curiosity) so there is a real choice. Sentence case, not Title Case.
        - Description: open with one sentence that repeats the main search words naturally, because the first line is what shows in search. Then 2 to 4 short lines saying what happens in the video, in plain kid-friendly language. Then a short closing line. Put hashtags on their own final line. No walls of keywords, no fake timestamps.
        - Tags: 10 to 15, all lowercase, mixing the exact topic, close variations, and a couple of broader terms. No single-letter or nonsense tags.
        - Hashtags: 3 to 5, relevant, each starting with #.
        - Thumbnail text: 4 words or fewer, big and readable, not a repeat of the full title.

        CONTEXT: \(category.guidance)
        """)

        if !kidName.isEmpty {
            lines.append("The child's first name is \(kidName). You may use the first name only — never a last name.")
        }
        if !channelName.isEmpty {
            lines.append("The channel is called \(channelName). You may mention it in the description.")
        }
        if !signOff.isEmpty {
            lines.append("End the description (above the hashtag line) with exactly this text: \(signOff)")
        }

        return lines.joined(separator: "\n\n")
    }

    private func userPrompt(category: VideoCategory, idea: String) -> String {
        """
        Category: \(category.label)

        What the video is about, in the child's own words:
        \(idea)
        """
    }

    // MARK: - Errors

    private static func error(status: Int, headers: HTTPURLResponse, data: Data) -> AnthropicError {
        let message = apiMessage(from: data)

        switch status {
        case 401, 403:
            return .badKey
        case 429:
            let retry = headers.value(forHTTPHeaderField: "retry-after").flatMap { Int($0) }
            return .rateLimited(retryAfter: retry)
        case 529:
            return .overloaded
        default:
            return .server(status, message)
        }
    }

    private static func apiMessage(from data: Data) -> String {
        struct Envelope: Decodable {
            struct Detail: Decodable { let message: String? }
            let error: Detail?
        }
        return (try? JSONDecoder().decode(Envelope.self, from: data))?.error?.message
            ?? "Unknown error."
    }

    // MARK: - Response

    private struct Envelope: Decodable {
        struct Block: Decodable {
            let type: String
            let text: String?
        }

        struct StopDetails: Decodable {
            let category: String?
            let explanation: String?
        }

        let content: [Block]
        let stopReason: String?
        let stopDetails: StopDetails?

        enum CodingKeys: String, CodingKey {
            case content
            case stopReason = "stop_reason"
            case stopDetails = "stop_details"
        }
    }

    private static func decodeEnvelope(_ data: Data) throws -> Envelope {
        do {
            return try JSONDecoder().decode(Envelope.self, from: data)
        } catch {
            throw AnthropicError.badResponse("Couldn't read the API response.")
        }
    }
}
