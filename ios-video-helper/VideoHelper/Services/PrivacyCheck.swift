import Foundation

/// Catches personal details before they leave the phone.
///
/// The system prompt already tells the model to drop identifying information,
/// but a kid typing "my school is Lincoln Elementary" shouldn't have it sent at
/// all — so this runs first and asks a grown-up to look.
enum PrivacyCheck {

    struct Warning: Identifiable {
        let id = UUID()
        let reason: String
    }

    private static let patterns: [(pattern: String, reason: String)] = [
        (#"[\w.+-]+@[\w-]+\.[\w.]+"#,
         "an email address"),
        (#"(?<!\d)(\+?\d[\d\s().-]{8,}\d)(?!\d)"#,
         "a phone number"),
        (#"\b\d{1,5}\s+[A-Za-z][A-Za-z.]*\s+(street|st|road|rd|avenue|ave|drive|dr|lane|ln|boulevard|blvd|court|ct|way)\b"#,
         "a street address"),
        (#"\b(my|our)\s+(school|teacher|class|classroom|address|street|phone|number)\b"#,
         "school or address details"),
        (#"\b(elementary|middle school|high school|primary school)\b"#,
         "a school name"),
    ]

    /// Returns a warning if the text looks like it contains something personal.
    static func inspect(_ text: String) -> Warning? {
        for (pattern, reason) in patterns {
            let range = NSRange(text.startIndex..., in: text)
            guard let regex = try? NSRegularExpression(
                pattern: pattern,
                options: [.caseInsensitive]
            ) else { continue }

            if regex.firstMatch(in: text, range: range) != nil {
                return Warning(reason: reason)
            }
        }
        return nil
    }
}
