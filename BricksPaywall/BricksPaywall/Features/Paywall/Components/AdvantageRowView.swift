import SwiftUI

struct AdvantageRowView: View {
    private enum Layout {
        // Figma: advantage row, icon 32, gap 12.
        static let spacing: CGFloat = 12
        static let iconSize: CGFloat = 32
    }

    let advantage: PaywallAdvantage

    var body: some View {
        HStack(alignment: .top, spacing: Layout.spacing) {
            Image(advantage.icon)
                .frame(width: Layout.iconSize, height: Layout.iconSize)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(advantage.title)
                    .font(Typography.bodyEmphasized)
                    .foregroundStyle(.textPrimary)
                Text(advantage.subtitle)
                    .font(Typography.body)
                    .foregroundStyle(.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
