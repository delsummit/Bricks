import SwiftUI

struct PaywallTitleView: View {
    private enum Layout {
        // Figma: "Text" block x 28, w 334; title gap 4.
        static let horizontalInset: CGFloat = 28
        static let spacing: CGFloat = 4
    }

    var body: some View {
        VStack(spacing: Layout.spacing) {
            Text(L10n.Paywall.title)
                .font(Typography.screenTitle)
                .foregroundStyle(.textHeading)
                .accessibilityAddTraits(.isHeader)
            Text(L10n.Paywall.subtitle)
                .font(Typography.body)
                .foregroundStyle(.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Layout.horizontalInset)
    }
}
