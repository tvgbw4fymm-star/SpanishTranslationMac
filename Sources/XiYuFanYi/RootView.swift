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
}
