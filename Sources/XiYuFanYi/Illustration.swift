import SwiftUI
import AppKit

/// Bundled sticker illustrations. Each case maps to a PNG in Resources/Icons;
/// when the bundle is missing (for example a raw `swift run` from the package)
/// the SF Symbol fallback is drawn instead.
enum AppIllustration: String, CaseIterable {
    case conversation
    case setting
    case document
    case sun

    var fallbackSymbol: String {
        switch self {
        case .conversation: "bubble.left.and.bubble.right"
        case .setting: "gearshape"
        case .document: "doc.text"
        case .sun: "sun.max"
        }
    }
}

struct IllustrationIcon: View {
    let name: AppIllustration
    var fallbackSize: CGFloat = 14

    var body: some View {
        if let image {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Image(systemName: name.fallbackSymbol)
                .font(.system(size: fallbackSize, weight: .medium))
                .accessibilityHidden(true)
        }
    }

    private var image: NSImage? {
        guard let url = Bundle.main.url(
            forResource: name.rawValue,
            withExtension: "png",
            subdirectory: "Icons"
        ) else { return nil }
        return NSImage(contentsOf: url)
    }
}
