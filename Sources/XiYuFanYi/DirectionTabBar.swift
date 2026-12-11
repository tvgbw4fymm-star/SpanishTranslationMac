import SwiftUI
import TranslationCore

/// The floating top control, using the same capsule language as the reading
/// app's tab bar. It reads as a tab bar, but both options are directions of the
/// same translation desk.
struct DirectionTabBar: View {
    let selection: TranslationDirection
    let onSelect: (TranslationDirection) -> Void

    @Namespace private var selectionNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 3) {
            ForEach(TranslationDirection.allCases) { direction in
                let isSelected = selection == direction
                Button {
                    guard !isSelected else { return }
                    if reduceMotion {
                        onSelect(direction)
                    } else {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            onSelect(direction)
                        }
                    }
                } label: {
                    HStack(spacing: 7) {
                        languageTag(
                            direction.isChineseToSpanish ? "中" : "ES",
                            isSelected: isSelected
                        )
                        Image(systemName: "arrow.right")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(isSelected ? RColor.textSecondary : RColor.textTertiary)
                        languageTag(
                            direction.isChineseToSpanish ? "ES" : "中",
                            isSelected: isSelected
                        )
                        Text(direction.isChineseToSpanish ? "中译西" : "西译中")
                            .font(RFont.ui(12, weight: .semibold))
                            .padding(.leading, 1)
                    }
                    .foregroundStyle(isSelected ? RColor.textPrimary : RColor.textSecondary)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(RColor.tabSelectionWash)
                                .shadow(color: RColor.shadow.opacity(0.75), radius: 6, x: 0, y: 2)
                                .matchedGeometryEffect(id: "direction-selection", in: selectionNamespace)
                        }
                    }
                    .overlay {
                        if isSelected {
                            Capsule().strokeBorder(RColor.border, lineWidth: 1)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(DirectionPressStyle(reduceMotion: reduceMotion))
                .accessibilityLabel(direction.menuTitle)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .help(direction == .chineseToSpanish ? "把中文翻成西语" : "把西语翻成中文")
            }
        }
        .padding(4)
        .background {
            Capsule().fill(.thinMaterial)
            Capsule().fill(RColor.tabBarWash)
        }
        .overlay {
            Capsule().strokeBorder(RColor.border, lineWidth: 1)
        }
        .glassEffect(.clear.interactive(), in: .capsule)
        .shadow(color: RColor.shadow, radius: 14, x: 0, y: 5)
        .fixedSize()
    }

    private func languageTag(_ text: String, isSelected: Bool) -> some View {
        Text(text)
            .font(text == "中" ? RFont.ui(10, weight: .semibold) : RFont.latin(9, weight: .semibold))
            .foregroundStyle(isSelected ? RColor.accent : RColor.textTertiary)
            .frame(width: 22, height: 18)
            .background(
                (isSelected ? RColor.accentSoft : RColor.textPrimary.opacity(0.055)),
                in: RoundedRectangle(cornerRadius: 5, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(
                        isSelected ? RColor.accent.opacity(0.16) : RColor.subtleBorder.opacity(0.6),
                        lineWidth: 0.7
                    )
            }
    }
}

private struct DirectionPressStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
