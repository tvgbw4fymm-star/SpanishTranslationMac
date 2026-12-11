import SwiftUI
import AppKit

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            FrostedGlassBackground()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            LinearGradient(
                colors: [RColor.windowVeilTop, RColor.windowVeilBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            GeometryReader { proxy in
                let scale = AppScale.factor
                VStack(spacing: 0) {
                    Group {
                        if model.showSettings {
                            SettingsView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .transition(.opacity)
                        } else {
                            TranslationView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    HStack(spacing: 0) {
                        utilityFooter
                        Spacer(minLength: 0)
                    }
                    .padding(.leading, 20)
                    .padding(.bottom, 16)
                    .padding(.top, 8)
                }
                .frame(width: proxy.size.width / scale, height: proxy.size.height / scale)
                .scaleEffect(scale, anchor: .topLeading)
            }
            .ignoresSafeArea(.container, edges: .top)

            WindowChromeConfigurator()
                .frame(width: 0, height: 0)
        }
        .background(Color.clear)
        .tint(RColor.accent)
        .alert(item: $model.alert) { item in
            Alert(
                title: Text(item.title),
                message: Text(item.message),
                dismissButton: .default(Text("好"))
            )
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: model.showSettings)
    }

    private var utilityFooter: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                model.openSettings()
            } label: {
                HStack(spacing: 6) {
                    Circle()
                        .fill(model.keychainHasKey ? RColor.success : RColor.warning)
                        .frame(width: 6, height: 6)
                    Text(model.keychainHasKey ? "AI 已就绪" : "AI 未配置")
                        .font(RFont.ui(10, weight: .medium))
                        .foregroundStyle(RColor.textSecondary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 9)
                .frame(height: 26)
                .background(RColor.cardWash.opacity(0.9), in: Capsule())
                .overlay(Capsule().strokeBorder(RColor.subtleBorder.opacity(0.7), lineWidth: 1))
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help(model.keychainHasKey ? "DeepSeek 已配置，可开始翻译" : "在设置中保存 DeepSeek Key 后即可翻译")
            .accessibilityLabel(model.keychainHasKey ? "DeepSeek 已配置" : "DeepSeek 未配置，打开设置")

            Button {
                model.openSettings()
            } label: {
                IllustrationIcon(name: .setting, fallbackSize: 12)
                    .frame(width: 16, height: 16)
                    .frame(width: 26, height: 26)
                    .background(RColor.cardWash.opacity(0.92), in: Circle())
                    .overlay(Circle().strokeBorder(RColor.subtleBorder.opacity(0.8), lineWidth: 1))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("设置（⌘,）")
            .accessibilityLabel("设置")
        }
    }
}
