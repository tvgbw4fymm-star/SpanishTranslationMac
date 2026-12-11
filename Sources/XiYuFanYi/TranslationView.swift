import SwiftUI
import AppKit
import TranslationCore

struct TranslationView: View {
    @EnvironmentObject private var model: AppModel
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    pageHeader
                    StyleShelf()
                        .disabled(model.isTranslating)
                        .opacity(model.isTranslating ? 0.72 : 1)
                    translationDesk
                }
                .frame(maxWidth: 1000)
                .padding(.horizontal, 34)
                .padding(.top, 12)
                .padding(.bottom, 50)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.never)
        }
        .onAppear { focusInput() }
        .onChange(of: model.focusToken) { _, _ in focusInput() }
        .onChange(of: model.sourceText) { _, _ in model.scheduleAutoTranslate() }
    }

    private var topBar: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            DirectionTabBar(selection: model.direction) { direction in
                model.setDirection(direction)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: 1000)
        .padding(.horizontal, 34)
        .padding(.top, 28)
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity)
    }

    private var pageHeader: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("西语翻译")
                        .font(RFont.pageTitle)
                        .foregroundStyle(RColor.textPrimary)
                    Text("TRADUCCIÓN")
                        .font(RFont.ui(9, weight: .semibold))
                        .tracking(1.7)
                        .foregroundStyle(RColor.accent.opacity(0.82))
                }
            }
            Spacer(minLength: 12)
            languageMark
        }
        .frame(minHeight: 44, alignment: .center)
    }

    private var languageMark: some View {
        HStack(spacing: 9) {
            Text("A")
                .font(RFont.latin(19, weight: .semibold))
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(RColor.accent.opacity(0.72))
            Text("文")
                .font(RFont.ui(18, weight: .semibold))
        }
        .foregroundStyle(RColor.accent)
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(RColor.accentSoft, in: Capsule())
        .overlay(Capsule().strokeBorder(RColor.accent.opacity(0.16), lineWidth: 1))
        .accessibilityHidden(true)
    }

    private var translationDesk: some View {
        HStack(alignment: .center, spacing: 0) {
            SourcePanel(inputFocused: $inputFocused)
                .frame(maxWidth: .infinity)
                .frame(height: 430)

            SwapDirectionButton {
                model.swapDirection()
            }
            .frame(width: 54)

            ResultPanel()
                .frame(maxWidth: .infinity)
                .frame(height: 430)
        }
    }

    private func focusInput() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 180_000_000)
            inputFocused = true
        }
    }
}

// MARK: - Source

private struct SourcePanel: View {
    @EnvironmentObject private var model: AppModel
    @FocusState.Binding var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.35)
            editor
            if showsFooter {
                Divider().opacity(0.35)
                footer
            }
        }
        .glassCard(radius: RRadius.card, padding: 0)
    }

    private var showsFooter: Bool {
        model.inputIsTooLong || !model.keychainHasKey
    }

    private var header: some View {
        HStack(spacing: 9) {
            Text(model.direction.sourcePanelTitle)
                .font(RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)
            Text(model.direction.isChineseToSpanish ? "ZH" : "ES")
                .font(RFont.ui(9, weight: .semibold))
                .tracking(1)
                .foregroundStyle(RColor.textTertiary.opacity(0.8))

            Spacer(minLength: 8)

            Text("\(model.characterCount) / \(model.maxCharacters)")
                .font(RFont.ui(10))
                .monospacedDigit()
                .foregroundStyle(model.inputIsTooLong ? RColor.error : RColor.textTertiary)
                .contentTransition(.numericText())

            Button {
                model.clearAll()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.system(size: 9, weight: .medium))
                    Text("清空")
                        .font(RFont.ui(10, weight: .medium))
                }
                .foregroundStyle(RColor.accent)
                .padding(.horizontal, 9)
                .frame(height: 25)
                .background(RColor.accentSoft, in: Capsule())
                .overlay(Capsule().strokeBorder(RColor.accent.opacity(0.22), lineWidth: 0.8))
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("清空（⌘K）")
            .accessibilityLabel("清空原文和译文")
            .padding(.leading, 2)
        }
        .padding(.horizontal, 18)
        .frame(height: 50)
    }

    private var editor: some View {
        TextEditor(text: $model.sourceText)
            .focused($inputFocused)
            .autocorrectionDisabled(true)
            .font(inputFont)
            .lineSpacing(7)
            .scrollContentBackground(.hidden)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .tint(RColor.accent)
            .accessibilityLabel(model.direction.isChineseToSpanish ? "中文原文" : "西班牙语原文")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var inputFont: Font {
        model.direction.isChineseToSpanish ? RFont.reading(17) : RFont.latin(17)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            footerStatus
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .frame(height: 40)
    }

    @ViewBuilder
    private var footerStatus: some View {
        if model.inputIsTooLong {
            Label("超出 \(model.maxCharacters) 字，请分段", systemImage: "exclamationmark.circle")
                .font(RFont.ui(10))
                .foregroundStyle(RColor.error)
        } else if !model.keychainHasKey {
            Button {
                model.openSettings()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "key.horizontal")
                        .font(.system(size: 8, weight: .medium))
                    Text("未配置 Key · 去设置")
                        .font(RFont.ui(10, weight: .medium))
                }
                .foregroundStyle(RColor.accent)
            }
            .buttonStyle(.plain)
            .help("在设置中保存 DeepSeek API Key")
        }
    }

}

// MARK: - Swap

private struct SwapDirectionButton: View {
    @EnvironmentObject private var model: AppModel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(RColor.accent)
                .frame(width: 40, height: 40)
                .background(RColor.cardWash, in: Circle())
                .overlay(Circle().strokeBorder(RColor.border, lineWidth: 1))
                .shadow(color: RColor.shadow.opacity(0.8), radius: 10, x: 0, y: 4)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help("交换翻译方向（⇧⌘X）")
        .accessibilityLabel("交换翻译方向")
    }
}

// MARK: - Result

private struct ResultPanel: View {
    @EnvironmentObject private var model: AppModel

    private var badgeText: String {
        let request = model.completedRequest ?? model.currentRequest
        return "\(request.region.flag) \(request.region.title) · \(request.register.title)"
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.35)
            bodyContent
        }
        .glassCard(radius: RRadius.card, padding: 0, wash: RColor.readingWash)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text(model.direction.targetPanelTitle)
                .font(RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)

            TonePill(text: badgeText, tone: .neutral)

            Spacer(minLength: 6)

            if let result = model.result, !result.translation.isEmpty, !model.isTranslating {
                Button {
                    model.copyResult()
                } label: {
                    Image(systemName: model.copied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(model.copied ? RColor.success : RColor.textSecondary)
                        .frame(width: 26, height: 26)
                        .background(RColor.cardWash.opacity(0.8), in: Circle())
                        .overlay(Circle().strokeBorder(RColor.subtleBorder.opacity(0.8), lineWidth: 0.8))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(model.copied ? "已复制" : "复制译文")
                .accessibilityLabel(model.copied ? "已复制译文" : "复制译文")
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 50)
    }

    @ViewBuilder
    private var bodyContent: some View {
        if model.isTranslating {
            loadingState
        } else if let message = model.errorMessage {
            errorState(message)
        } else if let result = model.result {
            resultState(result)
        } else {
            emptyState
        }
    }

    private var loadingState: some View {
        VStack(spacing: 13) {
            ZStack {
                Circle()
                    .fill(RColor.accentSoft)
                    .frame(width: 52, height: 52)
                ProgressView()
                    .controlSize(.small)
                    .tint(RColor.accent)
            }
            Text("正在翻译…")
                .font(RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)
            Button("取消") {
                model.cancelTranslation()
            }
            .buttonStyle(AppQuietButtonStyle())
            .controlSize(.small)
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 11) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(RColor.warning)
            Text("翻译没有完成")
                .font(RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)
            Text(message)
                .font(RFont.callout)
                .foregroundStyle(RColor.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(maxWidth: 330)

            HStack(spacing: 8) {
                if !model.keychainHasKey {
                    Button("去设置") {
                        model.openSettings()
                    }
                    .buttonStyle(AppQuietButtonStyle())
                }
                Button("重试") {
                    model.translate()
                }
                .buttonStyle(AppPrimaryButtonStyle())
                .disabled(!model.requestIsValid || !model.keychainHasKey)
            }
            .padding(.top, 3)
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func resultState(_ result: TranslationResult) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                Text(MixedFont.attributed(
                    result.translation,
                    size: model.direction.isChineseToSpanish ? 18 : 17
                ))
                .lineSpacing(7)
                .foregroundStyle(RColor.textPrimary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                .accessibilityLabel("译文")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 17)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicators(.never)
    }

    private var emptyState: some View {
        IllustrationIcon(name: .conversation, fallbackSize: 24)
            .frame(width: 62, height: 56)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
