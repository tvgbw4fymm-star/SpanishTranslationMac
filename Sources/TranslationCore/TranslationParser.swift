import Foundation

/// Tolerant parser: prefers the JSON envelope, but falls back to using the
/// model's text as the translation when it ignores the format contract.
public enum TranslationParser {
    public static func parse(_ raw: String) -> TranslationResult? {
        let cleaned = stripCodeFence(raw).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }

        if let payload = decodePayload(cleaned) {
            let translation = payload.translation.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !translation.isEmpty else { return nil }
            return TranslationResult(
                translation: stripOuterQuotes(translation),
                notes: sanitizeNotes(payload.notes ?? [])
            )
        }

        let fallback = stripOuterQuotes(cleaned)
        guard !fallback.isEmpty, fallback != "{}" else { return nil }
        return TranslationResult(translation: fallback, notes: [])
    }

    private static func decodePayload(_ text: String) -> Payload? {
        guard let start = text.firstIndex(of: "{"),
              let end = text.lastIndex(of: "}"),
              start <= end
        else { return nil }
        let json = String(text[start...end])
        guard let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(Payload.self, from: data)
    }

    private static func sanitizeNotes(_ raw: [String]) -> [String] {
        var seen = Set<String>()
        var notes: [String] = []
        for item in raw {
            let clean = item
                .replacingOccurrences(of: "\r\n", with: " ")
                .replacingOccurrences(of: "\n", with: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !clean.isEmpty else { continue }
            let clipped = String(clean.prefix(120))
            guard seen.insert(clipped).inserted else { continue }
            notes.append(clipped)
            if notes.count == 2 { break }
        }
        return notes
    }

    private static func stripCodeFence(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.hasPrefix("```") else { return text }
        if let firstNewline = text.firstIndex(of: "\n") {
            text = String(text[text.index(after: firstNewline)...])
        }
        if let closing = text.range(of: "```", options: .backwards) {
            text = String(text[..<closing.lowerBound])
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func stripOuterQuotes(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let pairs: [(Character, Character)] = [("\"", "\""), ("“", "”"), ("「", "」"), ("«", "»")]
        for (open, close) in pairs {
            if trimmed.count >= 2, trimmed.first == open, trimmed.last == close {
                return String(trimmed.dropFirst().dropLast())
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return trimmed
    }

    private struct Payload: Decodable {
        var translation: String
        var notes: [String]?

        private enum CodingKeys: String, CodingKey {
            case translation
            case notes
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            translation = (try? container.decode(String.self, forKey: .translation)) ?? ""
            notes = try? container.decode([String].self, forKey: .notes)
        }
    }
}
