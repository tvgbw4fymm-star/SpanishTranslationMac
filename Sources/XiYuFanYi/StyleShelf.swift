import SwiftUI
import TranslationCore

/// Register + regional flavour, grouped into one slim glass shelf above the
/// translation panels.
struct StyleShelf: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            registerSection
                .frame(width: 210, alignment: .leading)

            Rectangle()
                .fill(RColor.subtleBorder.opacity(0.8))
                .frame(width: 1, height: 48)
                .padding(.horizontal, 18)

            regionSection
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .glassCard(radius: 18, padding: 0)
    }

    private var registerSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("语气")
                .font(RFont.eyebrow)
                .foregroundStyle(RColor.textTertiary)
            RegisterSegmentedControl()
        }
    }

    private var regionSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("西语地区")
                .font(RFont.eyebrow)
                .foregroundStyle(RColor.textTertiary)

            HStack(spacing: 6) {
                ForEach(TranslationRegion.allCases) { region in
                    RegionChip(region: region, isSelected: model.region == region) {
                        model.setRegion(region)
                    }
                }
            }
        }
    }
}

/// Compact-mode replacement for the style shelf: the same controls inside a
/// popover anchored to the result panel's style pill.
struct StylePopoverContent: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 7) {
                Text("语气")
                    .font(RFont.eyebrow)
                    .foregroundStyle(RColor.textTertiary)
                RegisterSegmentedControl()
            }

            VStack(alignment: .leading, spacing: 7) {
                Text("西语地区")
                    .font(RFont.eyebrow)
                    .foregroundStyle(RColor.textTertiary)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 86), spacing: 6)],
                          alignment: .leading, spacing: 6) {
                    ForEach(TranslationRegion.allCases) { region in
                        RegionChip(region: region, isSelected: model.region == region) {
                            model.setRegion(region)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(width: 320)
        .background(RColor.cardWash)
    }
}

private struct RegisterSegmentedControl: View {
    @EnvironmentObject private var model: AppModel
    @Namespace private var registerNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 2) {
            ForEach(TranslationRegister.allCases) { option in
                let isSelected = model.register == option
                Button {
                    guard !isSelected else { return }
                    if reduceMotion {
                        model.setRegister(option)
                    } else {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                            model.setRegister(option)
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: option.symbolName)
                            .font(.system(size: 9, weight: .medium))
                        Text(option.title)
                            .font(RFont.ui(11, weight: .semibold))
                    }
                    .foregroundStyle(isSelected ? RColor.accent : RColor.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 28)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(RColor.tabSelectionWash)
                                .shadow(color: RColor.shadow.opacity(0.55), radius: 4, x: 0, y: 1)
                                .matchedGeometryEffect(id: "register-selection", in: registerNamespace)
                        }
                    }
                    .overlay {
                        if isSelected {
                            Capsule().strokeBorder(RColor.border, lineWidth: 0.8)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .help(option == .written ? "完整、规范，适合邮件和正式场合" : "自然、日常，像当面说话")
            }
        }
        .padding(3)
        .background(Capsule().fill(RColor.textPrimary.opacity(0.055)))
        .overlay(Capsule().strokeBorder(RColor.subtleBorder, lineWidth: 0.8))
    }
}

private struct RegionChip: View {
    let region: TranslationRegion
    let isSelected: Bool
    let action: () -> Void

    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(region.flag)
                    .font(.system(size: 11))
                    .accessibilityHidden(true)
                Text(region.title)
                    .font(RFont.ui(11, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? RColor.onAccent : RColor.textSecondary)
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background {
                Capsule()
                    .fill(isSelected ? RColor.accent : (hovering ? RColor.textPrimary.opacity(0.08) : RColor.fieldWash.opacity(0.58)))
            }
            .overlay {
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.white.opacity(0.24) : RColor.subtleBorder,
                        lineWidth: isSelected ? 1 : 0.8
                    )
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: hovering)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: isSelected)
        .help("\(region.localName) · \(region.brief)")
        .accessibilityLabel("\(region.title)西语")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
