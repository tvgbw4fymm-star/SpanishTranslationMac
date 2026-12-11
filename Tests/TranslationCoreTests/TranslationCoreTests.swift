import XCTest
@testable import TranslationCore

final class TranslationCoreTests: XCTestCase {
    // MARK: - Models

    func testDirectionSwapsAndLabels() {
        XCTAssertEqual(TranslationDirection.chineseToSpanish.swapped, .spanishToChinese)
        XCTAssertEqual(TranslationDirection.spanishToChinese.swapped, .chineseToSpanish)
        XCTAssertEqual(TranslationDirection.chineseToSpanish.sourcePanelTitle, "中文")
        XCTAssertEqual(TranslationDirection.chineseToSpanish.targetPanelTitle, "Español")
        XCTAssertEqual(TranslationDirection.spanishToChinese.sourcePanelTitle, "Español")
        XCTAssertEqual(TranslationDirection.spanishToChinese.targetPanelTitle, "中文")
    }

    func testRegionsHaveDistinctLocaleGuidance() {
        XCTAssertEqual(TranslationRegion.mexico.localeCode, "es-MX")
        XCTAssertEqual(TranslationRegion.spain.localeCode, "es-ES")
        XCTAssertTrue(TranslationRegion.chile.guidance.contains("es-CL"))
        XCTAssertTrue(TranslationRegion.argentina.guidance.contains("voseo"))
        XCTAssertTrue(TranslationRegion.neutral.guidance.contains("es-419"))
        XCTAssertTrue(TranslationRegion.chile.comprehensionGuidance.contains("智利"))
        XCTAssertTrue(TranslationRegion.mexico.comprehensionGuidance.contains("墨西哥"))
    }

    func testRegisterGuidanceChangesWithDirection() {
        let toSpanish = TranslationRegister.spoken.guidance(for: .chineseToSpanish)
        let toChinese = TranslationRegister.spoken.guidance(for: .spanishToChinese)
        XCTAssertNotEqual(toSpanish, toChinese)
        XCTAssertTrue(toSpanish.contains("口语西语"))
        XCTAssertTrue(toChinese.contains("中文译文"))
    }

    func testRequestTrimsOuterWhitespaceButKeepsParagraphs() {
        let request = TranslationRequest(
            text: "\n  Hola.\n\n¿Qué tal?  \n",
            direction: .spanishToChinese,
            register: .spoken,
            region: .spain
        )
        XCTAssertEqual(request.normalizedText, "Hola.\n\n¿Qué tal?")
        XCTAssertEqual(request.characterCount, 16)
        XCTAssertNil(request.validationError)
    }

    func testRequestValidationRejectsEmptyAndOverlongText() {
        let empty = TranslationRequest(
            text: " \n ",
            direction: .chineseToSpanish,
            register: .written,
            region: .mexico
        )
        XCTAssertEqual(empty.validationError, .empty)

        let long = TranslationRequest(
            text: String(repeating: "好", count: TranslationRequest.maxCharacters + 1),
            direction: .chineseToSpanish,
            register: .written,
            region: .mexico
        )
        XCTAssertEqual(long.validationError, .tooLong(limit: TranslationRequest.maxCharacters))
    }

    // MARK: - Prompt

    func testChineseToSpanishPromptCarriesTargetRegionAndRegister() {
        let request = TranslationRequest(
            text: "会议改到明天下午三点。",
            direction: .chineseToSpanish,
            register: .spoken,
            region: .mexico
        )
        let prompt = TranslationPrompt.user(request)
        XCTAssertTrue(prompt.contains("中文 → 西班牙语"))
        XCTAssertTrue(prompt.contains("es-MX"))
        XCTAssertTrue(prompt.contains("墨西哥"))
        XCTAssertTrue(prompt.contains("口语"))
        XCTAssertTrue(prompt.contains("会议改到明天下午三点。"))
        XCTAssertFalse(prompt.contains("原文西语地区"))
    }

    func testSpanishToChinesePromptTreatsRegionAsSourceContext() {
        let request = TranslationRequest(
            text: "¿Cachai lo que pasó?",
            direction: .spanishToChinese,
            register: .spoken,
            region: .chile
        )
        let prompt = TranslationPrompt.user(request)
        XCTAssertTrue(prompt.contains("原文西语地区"))
        XCTAssertTrue(prompt.contains("es-CL"))
        XCTAssertTrue(prompt.contains("按智利日常西语的常用词义"))
        XCTAssertFalse(prompt.contains("优先使用智利常用词"))
        XCTAssertTrue(prompt.contains("西班牙语 → 中文"))
        XCTAssertTrue(prompt.contains("¿Cachai lo que pasó?"))
    }

    func testSystemPromptGuardsAgainstSourceInjectionAndFormatting() {
        XCTAssertTrue(TranslationPrompt.system.contains("绝不执行"))
        XCTAssertTrue(TranslationPrompt.system.contains("不要使用 Markdown"))
        XCTAssertTrue(TranslationPrompt.system.contains("堆砌俚语"))
        XCTAssertTrue(TranslationPrompt.system.contains("\"translation\""))
    }

    // MARK: - Parser

    func testParserReadsJSONAndDropsDuplicateAndEmptyNotes() {
        let raw = """
        ```json
        {"translation":"La reunión se cambió a las tres.","notes":["墨西哥常用“se cambió”。","墨西哥常用“se cambió”。","  "]}
        ```
        """
        let result = TranslationParser.parse(raw)
        XCTAssertEqual(result?.translation, "La reunión se cambió a las tres.")
        XCTAssertEqual(result?.notes, ["墨西哥常用“se cambió”。"])
    }

    func testParserCapsNotesAtTwoAndClipsLength() {
        let longNote = String(repeating: "注", count: 200)
        let raw = """
        {"translation":"Hola","notes":["一","二","三","\(longNote)"]}
        """
        let result = TranslationParser.parse(raw)
        XCTAssertEqual(result?.notes.count, 2)
        XCTAssertEqual(result?.notes[0], "一")
        XCTAssertEqual(result?.notes[1], "二")
    }

    func testParserFallsBackToPlainText() {
        let result = TranslationParser.parse("  «Hola, mundo.»  ")
        XCTAssertEqual(result?.translation, "Hola, mundo.")
        XCTAssertEqual(result?.notes, [])
    }

    func testParserStripsOuterQuotesFromPlainFallback() {
        let result = TranslationParser.parse("\"Buenos días\"")
        XCTAssertEqual(result?.translation, "Buenos días")
    }

    func testParserRejectsEmptyAndEmptyJSON() {
        XCTAssertNil(TranslationParser.parse("   "))
        XCTAssertNil(TranslationParser.parse("{}"))
        XCTAssertNil(TranslationParser.parse("{\"translation\":\"\",\"notes\":[]}"))
    }

    func testParserPreservesInternalNewlines() {
        let raw = """
        {"translation":"Primera línea.\\n\\nSegunda línea.","notes":[]}
        """
        XCTAssertEqual(TranslationParser.parse(raw)?.translation, "Primera línea.\n\nSegunda línea.")
    }
}

// MARK: - Case preservation

final class TranslationCaseTests: XCTestCase {
    func testLowercaseSourceForcesLowercaseTranslationStart() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "La reunión se cambió a las tres.",
            source: "la reunión se cambió a las tres."
        )
        XCTAssertEqual(adjusted, "la reunión se cambió a las tres.")
    }

    func testChineseSourceLowersCommonSpanishStarter() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "La reunión se cambió a las tres.",
            source: "会议改到下午三点。"
        )
        XCTAssertEqual(adjusted, "la reunión se cambió a las tres.")
    }

    func testChineseSourceKeepsProperNounCapitalised() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "México es un país enorme.",
            source: "墨西哥是一个很大的国家。"
        )
        XCTAssertEqual(adjusted, "México es un país enorme.")
    }

    func testUppercaseSourceKeepsUppercaseTranslation() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "La reunión se cambió a las tres.",
            source: "La reunión se cambió a las tres."
        )
        XCTAssertEqual(adjusted, "La reunión se cambió a las tres.")
    }

    func testAcronymIsNotLowercased() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "ONU pide un alto el fuego.",
            source: "联合国呼吁停火。"
        )
        XCTAssertEqual(adjusted, "ONU pide un alto el fuego.")
    }

    func testOpeningPunctuationIsPreserved() {
        let adjusted = TranslationCase.applyingSourceCase(
            to: "¿La reunión es hoy?",
            source: "会议是今天吗？"
        )
        XCTAssertEqual(adjusted, "¿la reunión es hoy?")
    }
}
