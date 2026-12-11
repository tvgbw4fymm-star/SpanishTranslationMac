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
                .frame(width: proxy.size.width / scale, height: proxy.size.height / scale)
                .overlay(alignment: .bottomLeading) {
                    utilityFooter
                        .padding(.leading, 6)
                        .padding(.bottom, 24)
                }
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
                HStack(spacing: 2) {
                    Circle()
                        .fill(model.keychainHasKey ? RColor.success : RColor.textTertiary)
                        .frame(width: 4, height: 4)
                    Text("AI")
                        .font(RFont.ui(8, weight: .medium))
                        .foregroundStyle(RColor.textTertiary)
                }
                .frame(width: 26, height: 26)
                .background(RColor.cardWash.opacity(0.9), in: Circle())
                .overlay(Circle().strokeBorder(RColor.subtleBorder.opacity(0.7), lineWidth: 1))
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(model.keychainHasKey ? "DeepSeek 已配置，可开始翻译" : "在设置中保存 DeepSeek Key 后即可翻译")

            Button {
                model.openSettings()
            } label: {
                IllustrationIcon(name: .setting, fallbackSize: 11)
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
