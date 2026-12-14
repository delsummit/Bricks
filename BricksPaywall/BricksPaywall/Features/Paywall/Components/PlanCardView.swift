import SwiftUI

struct PlanCardView: View {
    private enum Layout {
        // Figma: plan card, padding 12, selector 24, gaps 8 / 2, border 2.
        static let padding: CGFloat = 12
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let selectorSize: CGFloat = 24
        static let borderWidth: CGFloat = 2
    }

    let option: PlanOption
    let isSelected: Bool
    let onSelect: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isAccessibilitySize: Bool { dynamicTypeSize.isAccessibilitySize }

    /// Horizontal at regular sizes; vertical at accessibility sizes, so no word is broken mid-way.
    private var flow: AnyLayout {
        isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Layout.spacing))
            : AnyLayout(HStackLayout(spacing: Layout.spacing))
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: isAccessibilitySize ? .top : .center, spacing: Layout.spacing) {
                Image(isSelected ? ImageAsset.selectorChecked : ImageAsset.selectorEmpty)
                    .frame(width: Layout.selectorSize, height: Layout.selectorSize)
                    .accessibilityHidden(true)
                flow {
                    VStack(alignment: .leading, spacing: Layout.textSpacing) {
                        flow {
                            Text(option.title)
                                .font(Typography.headline)
                                .foregroundStyle(.textPrimary)
                            if let badge = option.badge { BadgeView(text: badge) }
                        }
                        flow {
                            ForEach(Array(option.details.enumerated()), id: \.offset) { index, detail in
                                if index > 0, !isAccessibilitySize {
                                    Image(ImageAsset.separatorVertical).accessibilityHidden(true)
                                }
                                // Without it the stacks can cut a detail to one line instead of wrapping it.
                                Text(detail).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .font(Typography.footnote)
                        .foregroundStyle(.textSecondary)
                    }
                    if !isAccessibilitySize { Spacer(minLength: Layout.spacing) }
                    Text(option.price)
                        .font(Typography.headline)
                        .foregroundStyle(.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Layout.padding)
            .background(Color.backgroundSecondary, in: RoundedRectangle(cornerRadius: CornerRadius.card))
            .overlay {
                RoundedRectangle(cornerRadius: CornerRadius.card)
                    .strokeBorder(Color.accentPrimary, lineWidth: Layout.borderWidth)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(RoundedRectangle(cornerRadius: CornerRadius.card))
        }
        .buttonStyle(PlanCardButtonStyle())
        .opacity(isEnabled || isSelected ? 1 : Opacity.disabled)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Like `.plain`, but without the automatic dimming when disabled (the selected card stays opaque).
private struct PlanCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? Opacity.pressed : 1)
    }
}

private struct BadgeView: View {
    private enum Layout {
        // Figma: chip padding 8x2.
        static let horizontalPadding: CGFloat = 8
        static let verticalPadding: CGFloat = 2
    }

    @ScaledMetric(relativeTo: .caption2) private var fontSize = Typography.badgeSize

    let text: String

    var body: some View {
        Text(text)
            .textCase(.uppercase)
            .font(Typography.badge(size: fontSize))
            .foregroundStyle(.textOnAccent)
            // Wraps like the plan details instead of being cut.
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.vertical, Layout.verticalPadding)
            .background(Color.accentPositive, in: RoundedRectangle(cornerRadius: CornerRadius.badge))
    }
}
