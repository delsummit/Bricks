import SwiftUI

struct PaywallAdvantagesView: View {
    private enum Layout {
        // Figma: "Text" block x 28, w 334; advantages gap 12.
        static let horizontalInset: CGFloat = 28
        static let spacing: CGFloat = 12
    }

    let advantages: [PaywallAdvantage]

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.spacing) {
            ForEach(advantages) { AdvantageRowView(advantage: $0) }
        }
        .padding(.horizontal, Layout.horizontalInset)
    }
}
