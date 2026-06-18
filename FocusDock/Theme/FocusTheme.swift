import SwiftUI

enum FocusTheme {
    // MARK: - Color palette (preserved 1:1)
    static let blackGlass = Color(red: 0.02, green: 0.02, blue: 0.03)
    static let deepSpace = Color(red: 0.04, green: 0.06, blue: 0.09)
    static let siriCyan = Color(red: 0.24, green: 0.86, blue: 0.96)
    static let siriBlue = Color(red: 0.18, green: 0.54, blue: 1.0)
    static let siriViolet = Color(red: 0.52, green: 0.40, blue: 1.0)
    static let whitePrimary = Color.primary
    static let whiteSecondary = Color.secondary
    static let whiteMuted = Color.secondary.opacity(0.7)
    static let border = Color.primary.opacity(0.10)
    static let restGreen = Color(red: 0.20, green: 0.78, blue: 0.35)
    static let mint = Color(red: 0.39, green: 0.90, blue: 0.64)
    static let warning = Color(red: 1.0, green: 0.27, blue: 0.23)

    static let progressGradient = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.23, blue: 0.19),
            Color(red: 1.0, green: 0.58, blue: 0.0),
            Color(red: 1.0, green: 0.84, blue: 0.04),
            Color(red: 0.20, green: 0.78, blue: 0.35)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let restGradient = LinearGradient(
        colors: [restGreen, mint],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Native card container (replaces the heavy "GlassCard")

/// A standard macOS grouped container: subtle material fill, hairline border,
/// 10pt continuous corners — matches System Settings / sidebar cards.
struct Card<Content: View>: View {
    var cornerRadius: CGFloat = 10
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.background.secondary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )
    }
}

/// Section header used at the top of each card: native title + secondary caption.
struct SectionHeader<Accessory: View>: View {
    var title: String
    var subtitle: String?
    @ViewBuilder var accessory: Accessory

    init(_ title: String, subtitle: String? = nil, @ViewBuilder accessory: () -> Accessory = { EmptyView() }) {
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                if let subtitle {
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            accessory
        }
    }
}

// MARK: - Progress

/// Thin native-style progress bar. Keeps the brand gradient as the fill so the
/// color palette is preserved, but uses macOS proportions.
struct GradientProgressBar: View {
    var progress: Double
    var height: CGFloat = 6
    var isRest: Bool = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.10))

                Capsule()
                    .fill(isRest ? FocusTheme.restGradient : FocusTheme.progressGradient)
                    .frame(width: max(height, proxy.size.width * min(max(progress, 0), 1)))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Small labels

/// Native-feeling status capsule (think the small tinted badges in macOS apps).
struct ModePill: View {
    var title: String
    var color: Color
    var symbol: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 10, weight: .semibold))
            }
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(color.opacity(0.14), in: Capsule())
    }
}
