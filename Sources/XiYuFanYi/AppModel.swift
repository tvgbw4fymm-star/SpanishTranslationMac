import Foundation
import AppKit
import TranslationCore

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }
}

struct AppAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

enum TranslationAppError: LocalizedError {
    case missingKey
    case unparseable

    var errorDescription: String? {
        switch self {
        case .missingKey:
            return "还没有配置 DeepSeek Key。"
        case .unparseable:
            return "云端返回的内容无法解析成译文，请重试。"
        }
    }
}

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var direction: TranslationDirection {
        didSet { defaults.set(direction.rawValue, forKey: Keys.direction) }
    }
    @Published private(set) var register: TranslationRegister {
        didSet { defaults.set(register.rawValue, forKey: Keys.register) }
    }
    @Published private(set) var region: TranslationRegion {
        didSet { defaults.set(region.rawValue, forKey: Keys.region) }
    }
    @Published var appearance: AppAppearance {
        didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    @Published var sourceText = ""
    @Published private(set) var result: TranslationResult?
    @Published private(set) var completedRequest: TranslationRequest?
    @Published private(set) var isTranslating = false
    @Published var errorMessage: String?
    @Published private(set) var keychainHasKey = false
    @Published var showSettings = false
    @Published var copied = false
    @Published var focusToken = 0
    @Published var alert: AppAlert?

    private let keychain: KeychainStore
    private let client: DeepSeekClient
    private let defaults: UserDefaults
    private var translationTask: Task<Void, Never>?
    private var autoTranslateTask: Task<Void, Never>?
    private var activeTranslationID: UUID?
    private var copyResetTask: Task<Void, Never>?

    private enum Keys {
        static let direction = "translationDirection"
        static let register = "translationRegister"
        static let region = "translationRegion"
        static let appearance = "appAppearance"
    }

    init(
        keychain: KeychainStore = KeychainStore(),
        client: DeepSeekClient = DeepSeekClient(),
        defaults: UserDefaults = .standard
    ) {
        self.keychain = keychain
        self.client = client
        self.defaults = defaults

        direction = TranslationDirection(
            rawValue: defaults.string(forKey: Keys.direction) ?? ""
        ) ?? .chineseToSpanish
        register = TranslationRegister(
            rawValue: defaults.string(forKey: Keys.register) ?? ""
        ) ?? .written
        region = TranslationRegion(
            rawValue: defaults.string(forKey: Keys.region) ?? ""
        ) ?? .mexico
        appearance = AppAppearance(
            rawValue: defaults.string(forKey: Keys.appearance) ?? ""
        ) ?? .system

        keychainHasKey = keychain.hasKey
    }

    deinit {
        translationTask?.cancel()
        autoTranslateTask?.cancel()
        copyResetTask?.cancel()
    }

    // MARK: - Input

    var normalizedSource: String {
        TranslationText.normalized(sourceText)
    }

    var characterCount: Int {
        normalizedSource.count
    }

    var maxCharacters: Int {
        TranslationRequest.maxCharacters
    }

    var inputIsEmpty: Bool {
        normalizedSource.isEmpty
    }

    var inputIsTooLong: Bool {
        characterCount > maxCharacters
    }

    var currentRequest: TranslationRequest {
        TranslationRequest(
            text: sourceText,
            direction: direction,
            register: register,
            region: region
        )
    }

    var requestIsValid: Bool {
        currentRequest.isValid
    }

    // MARK: - Preferences

    func setDirection(_ newDirection: TranslationDirection) {
        guard newDirection != direction else { return }
        cancelTranslation()
        direction = newDirection
        result = nil
        completedRequest = nil
        errorMessage = nil
        copied = false
        focusToken += 1
        scheduleAutoTranslate(delay: 250_000_000)
    }

    func setRegister(_ newRegister: TranslationRegister) {
        guard newRegister != register else { return }
        register = newRegister
        errorMessage = nil
        copied = false
        scheduleAutoTranslate(delay: 250_000_000)
    }

    func setRegion(_ newRegion: TranslationRegion) {
        guard newRegion != region else { return }
        region = newRegion
        errorMessage = nil
        copied = false
        scheduleAutoTranslate(delay: 250_000_000)
    }

    func swapDirection() {
        cancelTranslation()
        let previousTranslation = result?.translation.trimmingCharacters(in: .whitespacesAndNewlines)
        if let previousTranslation, !previousTranslation.isEmpty {
            sourceText = previousTranslation
        }
        direction = direction.swapped
        result = nil
        completedRequest = nil
        errorMessage = nil
        copied = false
        focusToken += 1
        scheduleAutoTranslate(delay: 250_000_000)
    }

    func clearAll() {
        autoTranslateTask?.cancel()
        autoTranslateTask = nil
        cancelTranslation()
        sourceText = ""
        result = nil
        completedRequest = nil
        errorMessage = nil
        copied = false
        focusToken += 1
    }

    // MARK: - Realtime translation

    /// Debounces typing and control changes. The network call only starts after
    /// a short pause, so a whole sentence produces one request instead of one
    /// request per keystroke.
    func scheduleAutoTranslate(delay: UInt64 = 700_000_000) {
        autoTranslateTask?.cancel()
        autoTranslateTask = nil

        if isTranslating {
            cancelTranslation()
        }
        errorMessage = nil

        let normalized = normalizedSource
        guard !normalized.isEmpty else {
            result = nil
            completedRequest = nil
            copied = false
            return
        }
        guard !inputIsTooLong else {
            result = nil
            completedRequest = nil
            errorMessage = TranslationValidationError.tooLong(
                limit: maxCharacters
            ).localizedDescription
            return
        }
        guard keychainHasKey else { return }

        let snapshot = currentRequest
        if let completedRequest,
           completedRequest.normalizedText == normalized,
           completedRequest.direction == direction,
           completedRequest.register == register,
           completedRequest.region == region,
           result != nil {
            return
        }

        autoTranslateTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: delay)
            } catch {
                return
            }
            guard !Task.isCancelled, let self else { return }
            self.autoTranslateTask = nil
            guard self.currentRequest == snapshot else { return }
            self.startTranslation(openSettingsOnMissingKey: false)
        }
    }

    // MARK: - Translation

    func translate() {
        autoTranslateTask?.cancel()
        autoTranslateTask = nil
        startTranslation(openSettingsOnMissingKey: true)
    }

    private func startTranslation(openSettingsOnMissingKey: Bool) {
        guard !isTranslating, !showSettings else { return }
        let request = currentRequest

        if let validationError = request.validationError {
            errorMessage = validationError.localizedDescription
            return
        }
        guard keychainHasKey else {
            if openSettingsOnMissingKey {
                openSettings()
            } else {
                errorMessage = TranslationAppError.missingKey.localizedDescription
            }
            return
        }

        let key: String
        do {
            guard let stored = try keychain.readKey(), !stored.isEmpty else {
                keychainHasKey = false
                if openSettingsOnMissingKey {
                    openSettings()
                } else {
                    errorMessage = TranslationAppError.missingKey.localizedDescription
                }
                return
            }
            key = stored
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        errorMessage = nil
        result = nil
        completedRequest = nil
        copied = false
        isTranslating = true

        translationTask?.cancel()
        let runID = UUID()
        activeTranslationID = runID
        translationTask = Task { [weak self] in
            guard let self else { return }
            do {
                let raw = try await client.complete(
                    system: TranslationPrompt.system,
                    user: TranslationPrompt.user(request),
                    apiKey: key,
                    temperature: 0.3,
                    maxTokens: 5_000
                )
                try Task.checkCancellation()
                guard let parsed = TranslationParser.parse(raw) else {
                    throw TranslationAppError.unparseable
                }
                try Task.checkCancellation()
                guard activeTranslationID == runID else { return }
                var adjusted = parsed
                adjusted.translation = TranslationCase.applyingSourceCase(
                    to: parsed.translation,
                    source: request.normalizedText
                )
                result = adjusted
                completedRequest = request
                isTranslating = false
                activeTranslationID = nil
                translationTask = nil
            } catch is CancellationError {
                guard activeTranslationID == runID else { return }
                isTranslating = false
                activeTranslationID = nil
                translationTask = nil
            } catch {
                guard activeTranslationID == runID, !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
                isTranslating = false
                activeTranslationID = nil
                translationTask = nil
            }
        }
    }

    func cancelTranslation() {
        autoTranslateTask?.cancel()
        autoTranslateTask = nil
        activeTranslationID = nil
        translationTask?.cancel()
        translationTask = nil
        isTranslating = false
    }

    func copyResult() {
        guard let translation = result?.translation, !translation.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(translation, forType: .string)
        copied = true
        copyResetTask?.cancel()
        copyResetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            guard !Task.isCancelled else { return }
            self?.copied = false
        }
    }

    // MARK: - Settings

    func openSettings() {
        showSettings = true
    }

    func closeSettings() {
        showSettings = false
        focusToken += 1
        scheduleAutoTranslate(delay: 150_000_000)
    }

    @discardableResult
    func saveAPIKey(_ rawKey: String) -> Bool {
        let key = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return false }
        do {
            try keychain.save(key)
            keychainHasKey = true
            errorMessage = nil
            scheduleAutoTranslate(delay: 150_000_000)
            return true
        } catch {
            alert = AppAlert(title: "无法保存 Key", message: error.localizedDescription)
            return false
        }
    }

    @discardableResult
    func deleteAPIKey() -> Bool {
        do {
            try keychain.delete()
            keychainHasKey = false
            cancelTranslation()
            return true
        } catch {
            alert = AppAlert(title: "无法删除 Key", message: error.localizedDescription)
            return false
        }
    }
}
