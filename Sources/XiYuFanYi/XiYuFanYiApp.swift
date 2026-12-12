import SwiftUI
import AppKit

@main
struct XiYuFanYiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model: AppModel

    init() {
        AppFontRegistry.registerBundledFonts()
        _model = StateObject(wrappedValue: AppModel())
    }

    private var preferredScheme: ColorScheme? {
        switch model.appearance {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .preferredColorScheme(preferredScheme)
                .frame(minWidth: RLayout.minWindowSize.width,
                       minHeight: RLayout.minWindowSize.height)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1180, height: 840)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("翻译") {
                    model.translate()
                }
                .keyboardShortcut(.return, modifiers: .command)

                Button("交换语言") {
                    model.swapDirection()
                }
                .keyboardShortcut("x", modifiers: [.command, .shift])

                Button("清空") {
                    model.clearAll()
                }
                .keyboardShortcut("k", modifiers: .command)
            }
            CommandGroup(replacing: .appSettings) {
                Button("设置…") {
                    model.openSettings()
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.appearance = nil
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
