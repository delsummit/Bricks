import SwiftUI

/// Restore Purchases followed by the legal document links.
struct LegalLinksView: View {
    private enum Layout {
        // Figma: "Terms" row padding 16, gap 8, item padding 8x4.
        static let rowPadding: CGFloat = 16
        static let spacing: CGFloat = 8
        static let itemHorizontalPadding: CGFloat = 8
        static let itemVerticalPadding: CGFloat = 4
    }

    let documents: [LegalDocumentKind]
    let isRestoring: Bool
    let onRestore: () -> Void
    let onSelect: (LegalDocumentKind) -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Layout.spacing) { links }
            VStack(spacing: 0) { links }
        }
        .padding(.horizontal, Layout.rowPadding)
    }

    @ViewBuilder
    private var links: some View {
        // While restoring the row is disabled, but Restore keeps its full color with the spinner, like the CTA during a purchase.
        link(keepsFullOpacity: isRestoring, action: onRestore) {
            // The title keeps its width under the spinner, so the row does not reflow while restoring.
            Text(L10n.Paywall.restore)
                .opacity(isRestoring ? 0 : 1)
                .overlay {
                    if isRestoring {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.accentPrimary)
                    }
                }
        }
        .accessibilityLabel(L10n.Paywall.restore)

        ForEach(documents) { kind in
            link(action: { onSelect(kind) }) { Text(kind.title) }
        }
    }

    private func link<Label: View>(
        keepsFullOpacity: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) -> some View {
        Button(action: action, label: label)
            .font(Typography.footnote)
            .foregroundStyle(.accentPrimary)
            .padding(.horizontal, Layout.itemHorizontalPadding)
            .padding(.vertical, Layout.itemVerticalPadding)
            .opacity(isEnabled || keepsFullOpacity ? 1 : Opacity.disabled)
    }
}
