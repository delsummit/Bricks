import SwiftUI

struct PaywallIntroView: View {
    private enum Layout {
        // Figma: "Text" block x 28, w 334; gaps 20 / 4 / 12.
        static let horizontalInset: CGFloat = 28
        static let blockSpacing: CGFloat = 20
        static let titleSpacing: CGFloat = 4
        static let advantagesSpacing: CGFloat = 12
    }

    let advantages: [PaywallAdvantage]

    var body: some View {
        VStack(spacing: Layout.blockSpacing) {
            VStack(spacing: Layout.titleSpacing) {
                Text(L10n.Paywall.title)
                    .font(Typography.screenTitle)
                    .foregroundStyle(.textHeading)
                    .accessibilityAddTraits(.isHeader)
                Text(L10n.Paywall.subtitle)
                    .font(Typography.body)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: Layout.advantagesSpacing) {
                ForEach(advantages) { AdvantageRowView(advantage: $0) }
            }
        }
        .padding(.horizontal, Layout.horizontalInset)
    }
}
