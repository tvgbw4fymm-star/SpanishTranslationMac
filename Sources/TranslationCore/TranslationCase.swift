import Foundation

/// Keeps the target text's first letter in the same case as the source. Models
/// tend to capitalise a sentence even when the source is a lowercase fragment;
/// this restores the requested casing after parsing.
public enum TranslationCase {
    public static func applyingSourceCase(to translation: String, source: String) -> String {
        guard let firstLetterIndex = translation.firstIndex(where: { $0.isCasedLetter }) else {
            return translation
        }
        let firstLetter = translation[firstLetterIndex]
        guard firstLetter.isUppercase else { return translation }

        let firstWord = word(startingAt: firstLetterIndex, in: translation)
        guard !isAcronym(firstWord) else { return translation }

        let sourceCasedLetter = source.first(where: { $0.isCasedLetter })
        let shouldLower: Bool
        if let sourceCasedLetter {
            shouldLower = sourceCasedLetter.isLowercase
        } else {
            // Chinese, digits or punctuation have no case. Use a conservative
            // sentence-starter list so proper nouns such as México stay intact.
            shouldLower = commonSentenceStarters.contains(
                firstWord.trimmingCharacters(in: .punctuationCharacters).lowercased()
            )
        }
        guard shouldLower else { return translation }

        let prefix = translation[..<firstLetterIndex]
        let suffix = translation[translation.index(after: firstLetterIndex)...]
        return String(prefix) + firstLetter.lowercased() + suffix
    }

    private static func word(startingAt index: String.Index, in text: String) -> String {
        var end = index
        while end < text.endIndex, !text[end].isWhitespace, !text[end].isPunctuation {
            end = text.index(after: end)
        }
        return String(text[index..<end])
    }

    private static func isAcronym(_ word: String) -> Bool {
        let cased = word.filter(\.isCasedLetter)
        return cased.count >= 2 && cased.allSatisfy(\.isUppercase)
    }

    /// Common Spanish openers that should follow a caseless source without a
    /// capital letter. Proper nouns are deliberately absent.
    private static let commonSentenceStarters: Set<String> = [
        "la", "el", "los", "las", "un", "una", "unos", "unas",
        "este", "esta", "esto", "estos", "estas", "ese", "esa", "eso", "esos", "esas",
        "mi", "mis", "tu", "tus", "su", "sus", "nuestro", "nuestra",
        "me", "te", "se", "nos", "le", "les", "lo",
        "no", "sí", "si", "y", "pero", "que", "qué", "como", "cómo",
        "cuando", "cuándo", "donde", "dónde", "mientras", "aunque", "porque",
        "pues", "entonces", "además", "también",
        "por", "para", "con", "sin", "en", "de", "del", "al",
        "hoy", "mañana", "ayer", "ahora", "aquí", "allí",
        "hola", "buenos", "buenas", "gracias", "perdón", "disculpa",
        "necesito", "quiero", "queremos", "puedo", "podemos", "puedes",
        "tengo", "tenemos", "hay", "es", "son", "está", "están",
        "fue", "era", "será", "voy", "vamos", "va", "van",
        "dime", "dígame", "oye", "mira", "bienvenido", "bienvenidos",
        "mucho", "muchas", "otro", "otra", "todo", "toda"
    ]
}

private extension Character {
    var isCasedLetter: Bool {
        isLetter && (isUppercase || isLowercase)
    }
}
