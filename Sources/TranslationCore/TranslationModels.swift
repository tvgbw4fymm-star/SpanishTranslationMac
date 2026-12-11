import Foundation

/// Which side of the Chinese–Spanish pair is the source.
public enum TranslationDirection: String, CaseIterable, Identifiable, Codable, Sendable {
    case chineseToSpanish
    case spanishToChinese

    public var id: String { rawValue }

    public var swapped: TranslationDirection {
        switch self {
        case .chineseToSpanish: .spanishToChinese
        case .spanishToChinese: .chineseToSpanish
        }
    }

    public var isChineseToSpanish: Bool {
        self == .chineseToSpanish
    }

    /// Short label used on the direction switch.
    public var tabTitle: String {
        switch self {
        case .chineseToSpanish: "中 → 西"
        case .spanishToChinese: "西 → 中"
        }
    }

    public var menuTitle: String {
        switch self {
        case .chineseToSpanish: "中文 → 西班牙语"
        case .spanishToChinese: "西班牙语 → 中文"
        }
    }

    public var sourceLanguageName: String {
        switch self {
        case .chineseToSpanish: "中文"
        case .spanishToChinese: "西班牙语"
        }
    }

    public var targetLanguageName: String {
        switch self {
        case .chineseToSpanish: "西班牙语"
        case .spanishToChinese: "中文"
        }
    }

    public var sourcePanelTitle: String {
        switch self {
        case .chineseToSpanish: "中文"
        case .spanishToChinese: "Español"
        }
    }

    public var targetPanelTitle: String {
        switch self {
        case .chineseToSpanish: "Español"
        case .spanishToChinese: "中文"
        }
    }
}

/// The requested tone of the Spanish side. When translating Spanish into
/// Chinese, it also describes how the source should be read.
public enum TranslationRegister: String, CaseIterable, Identifiable, Codable, Sendable {
    case written
    case spoken

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .written: "书面语"
        case .spoken: "口语"
        }
    }

    public var brief: String {
        switch self {
        case .written: "完整 · 规范"
        case .spoken: "自然 · 日常"
        }
    }

    public var symbolName: String {
        switch self {
        case .written: "text.alignleft"
        case .spoken: "bubble.left.and.bubble.right"
        }
    }

    public func guidance(for direction: TranslationDirection) -> String {
        switch (self, direction) {
        case (.written, .chineseToSpanish):
            return "用完整、规范的书面西语，适合邮件、文件或正式场合。避免网络缩写、俚语和口头语气词；保持自然，不要写成公文腔。"
        case (.spoken, .chineseToSpanish):
            return "用地道、自然的口语西语，像母语者当面说话。可使用常见口语连接词和自然省略，但不堆砌俚语、不粗俗、不滥用语气词。"
        case (.written, .spanishToChinese):
            return "按规范的书面西语理解原文。中文译文用完整、规范的书面表达，避免网络用语和口头禅。"
        case (.spoken, .spanishToChinese):
            return "按自然口语理解原文，留意省略、语气词和口语搭配。中文译文也要像当面说话一样自然，避免书面腔。"
        }
    }
}

/// Regional flavour for the Spanish side.
public enum TranslationRegion: String, CaseIterable, Identifiable, Codable, Sendable {
    case spain
    case mexico
    case chile
    case argentina
    case colombia
    case neutral

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .spain: "西班牙"
        case .mexico: "墨西哥"
        case .chile: "智利"
        case .argentina: "阿根廷"
        case .colombia: "哥伦比亚"
        case .neutral: "中性"
        }
    }

    public var localName: String {
        switch self {
        case .spain: "España"
        case .mexico: "México"
        case .chile: "Chile"
        case .argentina: "Argentina"
        case .colombia: "Colombia"
        case .neutral: "Internacional"
        }
    }

    public var flag: String {
        switch self {
        case .spain: "🇪🇸"
        case .mexico: "🇲🇽"
        case .chile: "🇨🇱"
        case .argentina: "🇦🇷"
        case .colombia: "🇨🇴"
        case .neutral: "🌎"
        }
    }

    public var localeCode: String {
        switch self {
        case .spain: "es-ES"
        case .mexico: "es-MX"
        case .chile: "es-CL"
        case .argentina: "es-AR"
        case .colombia: "es-CO"
        case .neutral: "es-419"
        }
    }

    public var brief: String {
        switch self {
        case .spain: "伊比利亚用词"
        case .mexico: "墨西哥日常"
        case .chile: "智利说法"
        case .argentina: "里奥普拉滕塞"
        case .colombia: "哥伦比亚日常"
        case .neutral: "跨地区通用"
        }
    }

    /// How to *produce* Spanish in this region.
    public var guidance: String {
        switch self {
        case .spain:
            return "西班牙本土西语（es-ES）。优先使用西班牙常用词与句式，避免拉美专属说法。"
        case .mexico:
            return "墨西哥西语（es-MX）。优先使用墨西哥日常用词，避免 vosotros、西班牙专属俚语和刻意夸张的地方腔。"
        case .chile:
            return "智利西语（es-CL）。优先使用智利常用词与句式；口语里可以少量使用当地说法，但不要堆砌俚语。"
        case .argentina:
            return "阿根廷西语（es-AR，里奥普拉滕塞）。使用阿根廷常用词；口语中可使用 vos/voseo，书面语遵循当地规范，不模仿口音拼写。"
        case .colombia:
            return "哥伦比亚西语（es-CO）。使用哥伦比亚常见、中性的日常用词，避免单一地区的刻板腔调。"
        case .neutral:
            return "中性国际西语（es-419）。选择跨地区都自然、易懂的表达，避免任何国家专属俚语。"
        }
    }

    /// How to *read* Spanish from this region when the target is Chinese.
    public var comprehensionGuidance: String {
        switch self {
        case .spain:
            return "按西班牙本土西语的常用词义和句式理解原文，留意西班牙特有词汇。"
        case .mexico:
            return "按墨西哥日常西语的常用词义理解原文，留意墨西哥特有词、缩略和语气。"
        case .chile:
            return "按智利日常西语的常用词义理解原文，留意智利口语词、省略和语境。"
        case .argentina:
            return "按阿根廷（里奥普拉滕塞）西语的常用词义理解原文，留意 voseo 和本地表达。"
        case .colombia:
            return "按哥伦比亚常见日常西语的词义理解原文，避免按其他地区的俚语义猜测。"
        case .neutral:
            return "按跨地区通用的西语词义理解原文；遇到地区性词时结合上下文判断，不要臆测俚语义。"
        }
    }
}

public enum TranslationValidationError: LocalizedError, Equatable, Sendable {
    case empty
    case tooLong(limit: Int)

    public var errorDescription: String? {
        switch self {
        case .empty:
            return "请先输入要翻译的内容。"
        case .tooLong(let limit):
            return "一次最多翻译 \(limit) 个字符，请分段处理。"
        }
    }
}

/// One translation request. Text is kept verbatim apart from trimming the
/// outer whitespace; internal line breaks are preserved so paragraphs survive.
public struct TranslationRequest: Equatable, Sendable {
    public static let maxCharacters = 2_000

    public var text: String
    public var direction: TranslationDirection
    public var register: TranslationRegister
    public var region: TranslationRegion

    public init(
        text: String,
        direction: TranslationDirection,
        register: TranslationRegister,
        region: TranslationRegion
    ) {
        self.text = text
        self.direction = direction
        self.register = register
        self.region = region
    }

    public var normalizedText: String {
        TranslationText.normalized(text)
    }

    public var characterCount: Int {
        normalizedText.count
    }

    public var validationError: TranslationValidationError? {
        TranslationText.validationError(for: normalizedText)
    }

    public var isValid: Bool {
        validationError == nil
    }
}

public struct TranslationResult: Equatable, Sendable {
    public var translation: String
    public var notes: [String]

    public init(translation: String, notes: [String] = []) {
        self.translation = translation
        self.notes = notes
    }
}

public enum TranslationText {
    public static func normalized(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func validationError(for normalizedText: String) -> TranslationValidationError? {
        if normalizedText.isEmpty { return .empty }
        if normalizedText.count > TranslationRequest.maxCharacters {
            return .tooLong(limit: TranslationRequest.maxCharacters)
        }
        return nil
    }
}
