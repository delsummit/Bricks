import SwiftUI

struct PurchaseButton: View {
    private enum Layout {
        // Figma: "Button" h 54, padding 40x16.
        static let horizontalPadding: CGFloat = 40
        static let verticalPadding: CGFloat = 16
        /// Keeps the CTA label on one line at the largest text sizes.
        static let minimumTextScale: CGFloat = 0.7
    }

    let title: String
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title).lineLimit(1).minimumScaleFactor(Layout.minimumTextScale).opacity(isLoading ? 0 : 1)
                    // The plan switch is animated; the title is swapped instantly.
                    .animation(nil, value: title)
                if isLoading {
                    ProgressView()
                        .tint(.textOnAccent)
                        .accessibilityHidden(true)
                }
            }
            .font(Typography.headline)
            .foregroundStyle(.textOnAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Layout.verticalPadding)
            .padding(.horizontal, Layout.horizontalPadding)
            .background(Color.accentPrimary, in: RoundedRectangle(cornerRadius: CornerRadius.card))
        }
        .buttonStyle(PurchaseButtonStyle(isLoading: isLoading))
        .accessibilityLabel(title)
    }
}

private struct PurchaseButtonStyle: ButtonStyle {
    let isLoading: Bool

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(opacity(isPressed: configuration.isPressed))
    }

    /// While loading the button is disabled but keeps its full color with the spinner.
    private func opacity(isPressed: Bool) -> Double {
        if isPressed { return Opacity.pressed }
        return isEnabled || isLoading ? 1 : Opacity.disabled
    }
}
