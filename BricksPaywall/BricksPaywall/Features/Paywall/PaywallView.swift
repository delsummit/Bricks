import SwiftUI

struct PaywallView: View {
    private enum Layout {
        // Figma: "Content" starts at y 219; gaps 24 (sections), 16 (bottom), 12 (products), 8 (cards), 6 (button-conditions).
        static let contentTopInset: CGFloat = 219
        static let sectionSpacing: CGFloat = 24
        static let bottomSpacing: CGFloat = 16
        static let productsSpacing: CGFloat = 12
        static let cardsSpacing: CGFloat = 8
        static let conditionsSpacing: CGFloat = 6
        static let horizontalInset: CGFloat = 16
        // Figma: close glyph 32x32 at x 342 (trailing 16), top = safe-area top.
        static let closeGlyphSize: CGFloat = 32
        static let closeTrailingInset: CGFloat = 16
        static let closeHitInset = (HitTarget.minimum - closeGlyphSize) / 2
    }

    @StateObject private var viewModel: PaywallViewModel

    init(viewModel: @autoclosure @escaping () -> PaywallViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            content
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: LegalDocumentKind.self) {
                    LegalDocumentView(viewModel: viewModel.makeDocumentViewModel(for: $0))
                }
        }
        .alert(
            viewModel.alert?.title ?? "",
            isPresented: $viewModel.isAlertPresented,
            presenting: viewModel.alert
        ) { alert in
            switch alert {
            case .purchaseFailed:
                Button(L10n.Alert.tryAgain) { Task { await viewModel.purchase() } }
                Button(L10n.Alert.cancel, role: .cancel) {}
            case .purchaseSucceeded, .restoreSucceeded:
                Button(L10n.Alert.done) { viewModel.close() }
            case .nothingToRestore:
                Button(L10n.Alert.ok, role: .cancel) {}
            }
        } message: {
            Text($0.message)
        }
    }

    private var content: some View {
        GeometryReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                ZStack(alignment: .top) {
                    PaywallHeaderView()
                    // On phones taller than the mock the spare height goes between the advantages and
                    // the plans, so the intro stays on the header's fade and the purchase block at the bottom.
                    VStack(spacing: 0) {
                        PaywallIntroView(advantages: viewModel.advantages)
                        Spacer(minLength: Layout.sectionSpacing)
                        purchaseSection
                    }
                    .padding(.top, Layout.contentTopInset)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height + proxy.safeAreaInsets.top)
                }
            }
            // The header runs under the status bar like the mock; the bottom stays in the safe area.
            .ignoresSafeArea(edges: .top)
            .scrollBounceBasedOnSize()
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
        .overlay(alignment: .topTrailing) { closeButton }
    }

    private var purchaseSection: some View {
        VStack(spacing: Layout.bottomSpacing) {
            VStack(spacing: Layout.productsSpacing) {
                VStack(spacing: Layout.cardsSpacing) {
                    ForEach(viewModel.planOptions) { option in
                        PlanCardView(option: option, isSelected: option.id == viewModel.selectedPlanID) {
                            withAnimation(Motion.selection) { viewModel.selectPlan(option.id) }
                        }
                    }
                }
                .disabled(!viewModel.canSelectPlan)

                VStack(spacing: Layout.conditionsSpacing) {
                    PurchaseButton(title: viewModel.ctaTitle, isLoading: viewModel.isPurchasing) {
                        Task { await viewModel.purchase() }
                    }
                    .disabled(!viewModel.canPurchase)
                    conditions
                }
            }
            .padding(.horizontal, Layout.horizontalInset)

            LegalLinksView(
                documents: viewModel.documents,
                isRestoring: viewModel.isRestoring,
                onRestore: { Task { await viewModel.restore() } },
                onSelect: viewModel.openDocument
            )
            .disabled(viewModel.isBusy)
        }
    }

    private var conditions: some View {
        VStack(spacing: 0) {
            Text(L10n.Paywall.renewalTerms)
            Text(L10n.Paywall.cancellationTerms)
        }
        .font(Typography.caption)
        .foregroundStyle(.textSecondary)
        .multilineTextAlignment(.center)
    }

    private var closeButton: some View {
        Button(action: viewModel.close) {
            Image(ImageAsset.close)
                .frame(width: Layout.closeGlyphSize, height: Layout.closeGlyphSize)
                .frame(width: HitTarget.minimum, height: HitTarget.minimum)
                .contentShape(Rectangle())
        }
        .padding(.trailing, Layout.closeTrailingInset - Layout.closeHitInset)
        .offset(y: -Layout.closeHitInset)
        .accessibilityLabel(L10n.Paywall.close)
        .disabled(viewModel.isBusy)
        .opacity(viewModel.isBusy ? Opacity.disabled : 1)
    }
}

private extension View {
    @ViewBuilder
    func scrollBounceBasedOnSize() -> some View {
        if #available(iOS 16.4, *) {
            scrollBounceBehavior(.basedOnSize)
        } else {
            self
        }
    }
}

#Preview {
    PaywallView(viewModel: PaywallViewModel(
        plans: SubscriptionPlan.catalog,
        purchaseService: StubPurchaseService(script: [.success]),
        documentService: StubLegalDocumentService(),
        haptics: HapticsEngine(),
        priceFormatter: PriceFormatter(locale: StubStorefront.locale),
        percentFormatter: PercentFormatter(locale: StubStorefront.locale),
        onClose: {}
    ))
}
