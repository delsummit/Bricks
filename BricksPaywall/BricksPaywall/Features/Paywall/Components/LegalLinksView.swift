import SwiftUI

struct LegalLinksView: View {
    private enum Layout {
        // Figma: "Terms" row padding 16, gap 8, item padding 8x4.
        static let rowPadding: CGFloat = 16
        static let spacing: CGFloat = 8
        static let itemHorizontalPadding: CGFloat = 8
        static let itemVerticalPadding: CGFloat = 4
    }

    let documents: [LegalDocumentKind]
    let onSelect: (LegalDocumentKind) -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Layout.spacing) { links }
            VStack(spacing: 0) { links }
        }
        .padding(.horizontal, Layout.rowPadding)
        .opacity(isEnabled ? 1 : Opacity.disabled)
    }

    private var links: some View {
        ForEach(documents) { kind in
            Button(kind.title) { onSelect(kind) }
                .font(Typography.footnote)
                .foregroundStyle(.accentPrimary)
                .padding(.horizontal, Layout.itemHorizontalPadding)
                .padding(.vertical, Layout.itemVerticalPadding)
        }
    }
}
