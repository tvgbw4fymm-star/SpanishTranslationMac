import SwiftUI
import AppKit

// MARK: - Tokens

enum RSpace {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 48
}

enum RRadius {
    static let control: CGFloat = 11
    static let card: CGFloat = 20
    static let panel: CGFloat = 28
}

enum RColor {
    static func adaptive(_ light: UInt32, _ dark: UInt32,
                         lightAlpha: CGFloat = 1, darkAlpha: CGFloat = 1) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let hex = isDark ? dark : light
            return NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                           green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255,
                           alpha: isDark ? darkAlpha : lightAlpha)
        })
    }

    static let textPrimary = adaptive(0x141D30, 0xF5F7FC,
                                      lightAlpha: 0.90, darkAlpha: 0.92)
    static let textSecondary = adaptive(0x3B4962, 0xCAD2E2,
                                        lightAlpha: 0.78, darkAlpha: 0.78)
    static let textTertiary = adaptive(0x58667D, 0xA2AEC2,
                                       lightAlpha: 0.64, darkAlpha: 0.64)
    static let accent = adaptive(0x2F5EE0, 0x8EB2FF)
    static let onAccent = adaptive(0xFFFFFF, 0x0B1428)
    static let accentSoft = adaptive(0x345FC8, 0xA6C2FF, lightAlpha: 0.13, darkAlpha: 0.20)
    static let success = adaptive(0x1E7B54, 0x74D4A2)
    static let successSoft = adaptive(0x2E8A64, 0x74D4A2, lightAlpha: 0.13, darkAlpha: 0.18)
    static let warning = adaptive(0x9A6118, 0xF2C079)
    static let warningSoft = adaptive(0xB77A2B, 0xF2C079, lightAlpha: 0.14, darkAlpha: 0.18)
    static let error = adaptive(0xA83A41, 0xF0A0A5)
    static let errorSoft = adaptive(0xC04B52, 0xF0A0A5, lightAlpha: 0.13, darkAlpha: 0.18)
    static let cardWash = adaptive(0xFBFCFE, 0x161E2B, lightAlpha: 0.985, darkAlpha: 0.96)
    static let tabBarWash = adaptive(0xFFFFFF, 0x1A2232, lightAlpha: 0.80, darkAlpha: 0.78)
    static let tabSelectionWash = adaptive(0xFFFFFF, 0xFFFFFF, lightAlpha: 0.86, darkAlpha: 0.16)
    static let fieldWash = adaptive(0xFFFFFF, 0x0F141E, lightAlpha: 0.80, darkAlpha: 0.72)
    static let border = adaptive(0xFFFFFF, 0xFFFFFF, lightAlpha: 0.78, darkAlpha: 0.16)
    static let subtleBorder = adaptive(0x1E2D47, 0xFFFFFF, lightAlpha: 0.11, darkAlpha: 0.13)
    static let shadow = adaptive(0x1B2B4A, 0x000000, lightAlpha: 0.11, darkAlpha: 0.42)
    static let sidebarWash = adaptive(0xF7F9FD, 0x0B101A, lightAlpha: 0.95, darkAlpha: 0.94)
    static let windowVeilTop = adaptive(0xFFFFFF, 0x111724, lightAlpha: 0.84, darkAlpha: 0.78)
    static let windowVeilBottom = adaptive(0xEEF4FF, 0x0A0E17, lightAlpha: 0.78, darkAlpha: 0.82)
    static let selectionWash = adaptive(0x345FC8, 0xFFFFFF, lightAlpha: 0.11, darkAlpha: 0.11)
    static let hoverWash = adaptive(0xFFFFFF, 0xFFFFFF, lightAlpha: 0.42, darkAlpha: 0.08)
    static let readingWash = adaptive(0xFFFBF2, 0x191713, lightAlpha: 0.92, darkAlpha: 0.80)
    static let readingHighlight = adaptive(0xE8DEF8, 0x2A2337, lightAlpha: 0.96, darkAlpha: 0.82)
    static let readingGlow = adaptive(0x8E6FD0, 0xA98BE8, lightAlpha: 0.32, darkAlpha: 0.26)

    static let auroraBlue = adaptive(0xB9D1F6, 0x1E3154)
    static let auroraPink = adaptive(0xF3C4D1, 0x4B2134)
    static let auroraLavender = adaptive(0xDDD0F0, 0x30274B)
    static let auroraPeach = adaptive(0xF7D8BD, 0x4B3824)
}

enum AppScale {
    /// Whole-interface zoom. 1.0 = design size, 1.2 = everything 20% larger.
    static let factor: CGFloat = 1.1
}

enum RLayout {
    /// Smallest allowed window, shared by the SwiftUI scene and the NSWindow.
    static let minWindowSize = CGSize(width: 560, height: 400)
    /// Below either threshold the chrome collapses to the two translation panels.
    static let compactWidth: CGFloat = 880
    static let compactHeight: CGFloat = 520
}

enum RFont {
    static let family = "LXGW WenKai Light"
    /// Latin / Spanish text uses Avenir Next; Chinese keeps the bundled WenKai.
    static let latinFamily = "Avenir Next"
    /// PostScript name used by AppKit (NSFont needs the concrete face).
    static let latinPostScriptName = "AvenirNext-Regular"

    static func latin(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(latinFamily, size: size).weight(weight)
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(family, size: size).weight(weight)
    }

    static func reading(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(family, size: size).weight(weight)
    }

    static let pageTitle = ui(28, weight: .semibold)
    static let pageSubtitle = ui(13)
    static let sectionTitle = ui(19, weight: .semibold)
    static let cardTitle = ui(16, weight: .semibold)
    static let body = ui(14)
    static let callout = ui(13)
    static let caption = ui(12)
    static let eyebrow = ui(11, weight: .medium)
}

// MARK: - Background

struct AuroraBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color(red: 0.050, green: 0.064, blue: 0.099),
                       Color(red: 0.071, green: 0.082, blue: 0.132)]
                    : [Color(red: 0.948, green: 0.963, blue: 0.994),
                       Color(red: 0.902, green: 0.925, blue: 0.971)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    blob(RColor.auroraBlue.opacity(colorScheme == .dark ? 0.90 : 0.76), size: w * 0.82)
                        .offset(x: -w * 0.32, y: -h * 0.38)
                    blob(RColor.auroraPink.opacity(colorScheme == .dark ? 0.62 : 0.58), size: w * 0.68)
                        .offset(x: w * 0.37, y: -h * 0.15)
                    blob(RColor.auroraLavender.opacity(colorScheme == .dark ? 0.64 : 0.66), size: w * 0.72)
                        .offset(x: -w * 0.25, y: h * 0.48)
                    blob(RColor.auroraPeach.opacity(colorScheme == .dark ? 0.44 : 0.48), size: w * 0.60)
                        .offset(x: w * 0.35, y: h * 0.44)
                }
                .frame(width: w, height: h)
            }

            LinearGradient(
                colors: [
                    Color.white.opacity(colorScheme == .dark ? 0.01 : 0.12),
                    Color.clear,
                    Color.black.opacity(colorScheme == .dark ? 0.13 : 0.015)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func blob(_ color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color, color.opacity(0)],
                                 center: .center,
                                 startRadius: 0,
                                 endRadius: size * 0.5))
            .frame(width: size, height: size)
            .blur(radius: 64)
    }
}

// MARK: - Surfaces and controls

struct GlassCard: ViewModifier {
    var radius: CGFloat = RRadius.card
    var padding: CGFloat = RSpace.xl
    var wash: Color = RColor.cardWash
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.thinMaterial)
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(wash)
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                RColor.border,
                                RColor.border.opacity(colorScheme == .dark ? 0.45 : 0.52),
                                RColor.subtleBorder
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: RColor.shadow, radius: 20, x: 0, y: 8)
    }
}

extension View {
    func glassCard(
        radius: CGFloat = RRadius.card,
        padding: CGFloat = RSpace.xl,
        wash: Color = RColor.cardWash
    ) -> some View {
        modifier(GlassCard(radius: radius, padding: padding, wash: wash))
    }
}

struct AppPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(RFont.ui(13, weight: .semibold))
            .foregroundStyle(RColor.onAccent)
            .padding(.horizontal, 16)
            .frame(minHeight: 34)
            .background {
                Capsule().fill(
                    LinearGradient(
                        colors: [RColor.accent, RColor.accent.opacity(0.86)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.24), lineWidth: 1))
            .shadow(color: RColor.accent.opacity(isEnabled ? 0.24 : 0), radius: 8, x: 0, y: 3)
            .opacity(isEnabled ? 1 : 0.42)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

struct AppQuietButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(RFont.ui(13, weight: .medium))
            .foregroundStyle(RColor.textPrimary)
            .padding(.horizontal, 13)
            .frame(minHeight: 34)
            .background(RColor.cardWash, in: Capsule())
            .overlay(Capsule().strokeBorder(RColor.subtleBorder, lineWidth: 1))
            .glassEffect(.clear.interactive(), in: .capsule)
            .opacity(isEnabled ? 1 : 0.38)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

struct AppIconButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var size: CGFloat = 36
    var selected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(selected ? RColor.accent : RColor.textSecondary)
            .frame(width: size, height: size)
            .background(RColor.cardWash, in: Circle())
            .overlay(Circle().strokeBorder(selected ? RColor.accent.opacity(0.3) : RColor.subtleBorder,
                                           lineWidth: 1))
            .glassEffect(.clear.interactive(), in: .circle)
            .opacity(isEnabled ? 1 : 0.36)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Circle())
    }
}

struct TonePill: View {
    enum Tone { case neutral, accent, success, warning, error }

    let text: String
    var icon: String? = nil
    var tone: Tone = .neutral

    private var foreground: Color {
        switch tone {
        case .neutral: RColor.textSecondary
        case .accent: RColor.accent
        case .success: RColor.success
        case .warning: RColor.warning
        case .error: RColor.error
        }
    }

    private var background: Color {
        switch tone {
        case .neutral: RColor.textPrimary.opacity(0.06)
        case .accent: RColor.accentSoft
        case .success: RColor.successSoft
        case .warning: RColor.warningSoft
        case .error: RColor.errorSoft
        }
    }

    var body: some View {
        HStack(spacing: 5) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
            }
            Text(text)
                .font(RFont.caption.weight(.medium))
                .lineLimit(1)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(background, in: Capsule())
        .overlay(Capsule().strokeBorder(foreground.opacity(0.16), lineWidth: 0.8))
    }
}

struct ThinProgressBar: View {
    let value: Double
    var tint: Color = RColor.accent
    var height: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(RColor.textPrimary.opacity(0.09))
                Capsule()
                    .fill(tint)
                    .frame(width: max(height, geo.size.width * min(max(value, 0), 1)))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

// MARK: - Native window glass

struct FrostedGlassBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .underWindowBackground
        view.blendingMode = .behindWindow
        view.state = .active
        view.isEmphasized = false
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.clear.cgColor
        view.alphaValue = 0.90
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = .underWindowBackground
        nsView.blendingMode = .behindWindow
        nsView.state = .active
        nsView.isEmphasized = false
        nsView.alphaValue = 0.90
    }
}

struct WindowChromeConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)
        DispatchQueue.main.async {
            configure(window: view.window)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            configure(window: nsView.window)
        }
    }

    private func configure(window: NSWindow?) {
        guard let window else { return }
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.styleMask.insert(.fullSizeContentView)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.minSize = NSSize(width: RLayout.minWindowSize.width,
                                height: RLayout.minWindowSize.height)
        window.title = "西语翻译"
        window.contentView?.wantsLayer = true
    }
}

// MARK: - Formatting

enum RFormat {
    static func percent(_ value: Double) -> String {
        "\(Int((min(max(value, 0), 1) * 100).rounded()))%"
    }

    static func dateTime(_ date: Date) -> String {
        date.formatted(date: .abbreviated, time: .shortened)
    }

    static func shortDate(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.month, .day], from: date)
        return "\(parts.month ?? 0)/\(parts.day ?? 0)"
    }

    static func dayLabel(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.month, .day], from: date)
        return "\(parts.month ?? 0)月\(parts.day ?? 0)日"
    }

    static func relativeDay(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "今天" }
        if calendar.isDateInYesterday(date) { return "昨天" }
        return dayLabel(date)
    }
}


/// Assigns per-script fonts: CJK runs keep WenKai, everything else uses Avenir Next.
/// Used for display surfaces that mix Chinese explanations with Spanish words.
enum MixedFont {
    static func isCJK(_ text: String) -> Bool {
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x3000...0x303F, 0x4E00...0x9FFF, 0xF900...0xFAFF, 0xFF00...0xFFEF:
                return true
            default:
                continue
            }
        }
        return false
    }

    static func apply(to attributed: inout AttributedString, size: CGFloat, weight: Font.Weight = .regular) {
        let ranges = attributed.runs.map(\.range)
        for range in ranges {
            let chunk = String(attributed[range].characters)
            guard !chunk.isEmpty else { continue }
            let font: Font = isCJK(chunk)
                ? RFont.ui(size, weight: weight)
                : RFont.latin(size, weight: weight)
            attributed[range].font = font
        }
    }

    static func attributed(_ text: String, size: CGFloat, weight: Font.Weight = .regular) -> AttributedString {
        var result = AttributedString(text)
        apply(to: &result, size: size, weight: weight)
        return result
    }
}
