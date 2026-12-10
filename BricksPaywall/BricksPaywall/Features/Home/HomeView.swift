import SwiftUI

struct HomeView: View {
    private enum Layout {
        // No mock for this screen: the paywall's inset and gaps.
        static let padding: CGFloat = 16
        static let sectionSpacing: CGFloat = 24
        static let textSpacing: CGFloat = 4
    }

    @StateObject private var viewModel: HomeViewModel

    init(viewModel: @autoclosure @escaping () -> HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        VStack(spacing: Layout.sectionSpacing) {
            VStack(spacing: Layout.textSpacing) {
                Text(L10n.Home.title)
                    .font(Typography.documentTitle)
                    .foregroundStyle(.textHeading)
                    .accessibilityAddTraits(.isHeader)
                Text(viewModel.statusText)
                    .font(Typography.body)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)

            Button(L10n.Home.openPaywall, action: viewModel.openPaywall)
                .font(Typography.headline)
                .buttonStyle(.borderedProminent)
                .tint(.accentPrimary)
        }
        .padding(Layout.padding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backgroundPrimary.ignoresSafeArea())
        .fullScreenCover(isPresented: $viewModel.isPaywallPresented) {
            PaywallView(viewModel: viewModel.makePaywallViewModel())
        }
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel(
        plans: SubscriptionPlan.catalog,
        purchaseService: StubPurchaseService(script: [.success]),
        documentService: StubLegalDocumentService(),
        haptics: HapticsEngine(),
        priceFormatter: PriceFormatter(locale: StubStorefront.locale),
        percentFormatter: PercentFormatter(locale: StubStorefront.locale)
    ))
}
