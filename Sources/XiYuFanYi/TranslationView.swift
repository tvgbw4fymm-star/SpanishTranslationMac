import SwiftUI
import AppKit
import TranslationCore

struct TranslationView: View {
    @EnvironmentObject private var model: AppModel
    @FocusState private var inputFocused: Bool

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < RLayout.compactWidth
                || proxy.size.height < RLayout.compactHeight

            VStack(spacing: 0) {
                if !compact {
                    topBar
                }

                VStack(alignment: .leading, spacing: compact ? 0 : 14) {
                    if !compact {
                        StyleShelf()
                    }
                    translationDesk(compact: compact)
                }
                .frame(maxWidth: 1000)
                .padding(.horizontal, compact ? 14 : 34)
                // Compact panels start at the window top, so leave room for the
                // traffic lights before the first row of content.
                .padding(.top, compact ? 38 : 14)
                .padding(.bottom, compact ? 14 : 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .onAppear { focusInput() }
        .onChange(of: model.focusToken) { _, _ in focusInput() }
        .onChange(of: model.sourceText) { _, _ in model.scheduleAutoTranslate() }
    }

    private var topBar: some View {
        HStack(spacing: 0) {
            // Clears the traffic-light band of the hidden title bar.
            SettingsGearButton()
                .padding(.leading, 50)
                .frame(width: 94, alignment: .leading)
            Spacer(minLength: 0)
            DirectionTabBar(selection: model.direction) { direction in
                model.setDirection(direction)
            }
            Spacer(minLength: 0)
            Color.clear
                .frame(width: 94, height: 1)
        }
        .frame(maxWidth: 1000)
        .padding(.horizontal, 34)
        .padding(.top, 28)
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity)
    }

    private func translationDesk(compact: Bool) -> some View {
        HStack(alignment: .center, spacing: 0) {
            SourcePanel(inputFocused: $inputFocused, isCompact: compact)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            SwapDirectionButton(compact: compact) {
                model.swapDirection()
            }
            .frame(width: compact ? 34 : 68)

            ResultPanel(isCompact: compact)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity)
        .frame(minHeight: compact ? 200 : 320)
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
    var isCompact = false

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
        HStack(spacing: isCompact ? 7 : 9) {
            if isCompact {
                SettingsGearButton(size: 26)
                    .padding(.trailing, 1)
            }

            Text(model.direction.sourcePanelTitle)
                .font(isCompact ? RFont.ui(14, weight: .semibold) : RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .layoutPriority(isCompact ? 1 : 0)

            if !isCompact {
                Text(model.direction.isChineseToSpanish ? "ZH" : "ES")
                    .font(RFont.ui(9, weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(RColor.textTertiary.opacity(0.8))
            }

            Spacer(minLength: 6)

            Text("\(model.characterCount) / \(model.maxCharacters)")
                .font(RFont.ui(isCompact ? 9 : 10))
                .monospacedDigit()
                .foregroundStyle(model.inputIsTooLong ? RColor.error : RColor.textTertiary)
                .contentTransition(.numericText())
                .lineLimit(1)
                .layoutPriority(1)

            Button {
                model.clearAll()
            } label: {
                if isCompact {
                    Image(systemName: "trash")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(RColor.accent)
                        .frame(width: 24, height: 24)
                        .background(RColor.accentSoft, in: Circle())
                        .contentShape(Circle())
                } else {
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
            }
            .buttonStyle(.plain)
            .help("清空（⌘K）")
            .accessibilityLabel("清空原文和译文")
            .padding(.leading, 2)
        }
        .padding(.horizontal, isCompact ? 12 : 18)
        .frame(height: isCompact ? 40 : 50)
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
    let compact: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: compact ? 10 : 13, weight: .semibold))
                .foregroundStyle(RColor.accent)
                .frame(width: compact ? 30 : 40, height: compact ? 30 : 40)
                .background(RColor.cardWash, in: Circle())
                .overlay(Circle().strokeBorder(RColor.border, lineWidth: 1))
                .shadow(color: RColor.shadow.opacity(0.8),
                        radius: compact ? 6 : 10, x: 0, y: compact ? 2 : 4)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help("交换翻译方向（⇧⌘X）")
        .accessibilityLabel("交换翻译方向")
    }
}

// MARK: - Settings gear

/// Small settings entry point that lives beside the source panel title.
struct SettingsGearButton: View {
    @EnvironmentObject private var model: AppModel
    var size: CGFloat = 30

    var body: some View {
        Button {
            model.openSettings()
        } label: {
            ZStack(alignment: .topTrailing) {
                IllustrationIcon(name: .setting, fallbackSize: size * 0.44)
                    .frame(width: size * 0.52, height: size * 0.52)
                    .frame(width: size, height: size)
                    .background(RColor.cardWash, in: Circle())
                    .overlay(Circle().strokeBorder(RColor.subtleBorder, lineWidth: 1))
                    .contentShape(Circle())

                if !model.keychainHasKey {
                    Circle()
                        .fill(RColor.warning)
                        .frame(width: 7, height: 7)
                        .overlay(Circle().strokeBorder(RColor.cardWash, lineWidth: 1.5))
                        .offset(x: 1, y: -1)
                }
            }
        }
        .buttonStyle(.plain)
        .help(model.keychainHasKey ? "设置（⌘,）" : "未配置 DeepSeek Key，打开设置")
        .accessibilityLabel(model.keychainHasKey ? "设置" : "设置，DeepSeek Key 未配置")
    }
}

// MARK: - Result

private struct ResultPanel: View {
    @EnvironmentObject private var model: AppModel
    var isCompact = false
    @State private var showStylePopover = false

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
        HStack(spacing: isCompact ? 6 : 8) {
            Text(model.direction.targetPanelTitle)
                .font(isCompact ? RFont.latin(14, weight: .semibold) : RFont.cardTitle)
                .foregroundStyle(RColor.textPrimary)
                .lineLimit(1)

            if isCompact {
                Button {
                    showStylePopover.toggle()
                } label: {
                    TonePill(text: badgeText, tone: .neutral)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .help("切换语气与地区")
                .accessibilityLabel("语气与地区：\(badgeText)")
                .accessibilityHint("打开语气与地区选择")
                .popover(isPresented: $showStylePopover, arrowEdge: .bottom) {
                    StylePopoverContent()
                }
            } else {
                TonePill(text: badgeText, tone: .neutral)
                    .layoutPriority(1)
            }

            Spacer(minLength: 4)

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
        .padding(.horizontal, isCompact ? 12 : 18)
        .frame(height: isCompact ? 40 : 50)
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
        VStack(spacing: 14) {
            IllustrationIcon(name: .conversation, fallbackSize: 24)
                .frame(width: 62, height: 56)
            Text("输入原文后自动翻译")
                .font(RFont.callout)
                .foregroundStyle(RColor.textTertiary)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
