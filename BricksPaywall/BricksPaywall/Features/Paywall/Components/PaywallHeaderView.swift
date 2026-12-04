import SwiftUI

/// Hero photo fading into the screen background.
struct PaywallHeaderView: View {
    private enum Layout {
        // Figma: "Background Image" frame 390x270.
        static let height: CGFloat = 270
        // Figma: image 393x294 at y -55.
        static let imageOffset: CGFloat = -55
        // Figma: gradient y 217...297, solid from 49.17 %.
        static let gradientHeight: CGFloat = 80
        static let gradientOffset: CGFloat = 27
        static let gradientSolidLocation: CGFloat = 0.49
    }

    var body: some View {
        Color.backgroundHero
            .frame(height: Layout.height)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .top) {
                Image(ImageAsset.paywallHero)
                    .resizable()
                    .scaledToFill()
                    .offset(y: Layout.imageOffset)
            }
            .overlay(alignment: .bottom) {
                LinearGradient(
                    stops: [
                        .init(color: Color.backgroundPrimary.opacity(0), location: 0),
                        .init(color: .backgroundPrimary, location: Layout.gradientSolidLocation)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: Layout.gradientHeight)
                .offset(y: Layout.gradientOffset)
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
