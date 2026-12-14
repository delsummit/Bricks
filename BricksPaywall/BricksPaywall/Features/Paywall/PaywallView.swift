import SwiftUI

struct PaywallView: View {
    private enum Layout {
        // Figma: "Content" starts at y 219; gaps 24 (sections), 20 (title-advantages), 16 (bottom), 12 (products), 8 (cards), 6 (button-conditions).
        static let contentTopInset: CGFloat = 219
        static let sectionSpacing: CGFloat = 24
        static let introSpacing: CGFloat = 20
        static let bottomSpacing: CGFloat = 16
        static let productsSpacing: CGFloat = 12
        static let cardsSpacing: CGFloat = 8
        static let conditionsSpacing: CGFloat = 6
        static let horizontalInset: CGFloat = 16
        /// Gap above the pinned block; with the content's bottom padding it adds up to `sectionSpacing`.
        static let pinnedTopPadding: CGFloat = 12
        /// Screens below this height (iPhone SE: 667) cannot hold the intro and the whole purchase section.
        static let shortScreenHeight: CGFloat = 700
        /// Strip under the pinned CTA; with `conditionsSpacing` it keeps the CTA 16 pt off the screen edge.
        static let compactBottomInset: CGFloat = 10
        // Figma: close glyph 32x32 at x 342 (trailing 16), top = safe-area top.
        static let closeGlyphSize: CGFloat = 32
        static let closeTrailingInset: CGFloat = 16
        static let closeHitInset = (HitTarget.minimum - closeGlyphSize) / 2
    }

    private static let compactSpace = "compactContent"

    @StateObject private var viewModel: PaywallViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.verticalSizeClass) private var verticalSizeClass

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
            if isCompact(screenHeight: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom) {
                compactContent(height: proxy.size.height)
            } else {
                regularContent
            }
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
        .overlay(alignment: .topTrailing) { closeButton }
    }

    private func isCompact(screenHeight: CGFloat) -> Bool {
        dynamicTypeSize.isAccessibilitySize
            || verticalSizeClass == .compact
            || screenHeight < Layout.shortScreenHeight
    }

    /// The whole purchase section is pinned, only the header and the intro scroll.
    private var regularContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            ZStack(alignment: .top) {
                PaywallHeaderView()
                VStack(spacing: Layout.introSpacing) {
                    PaywallTitleView()
                    PaywallAdvantagesView(advantages: viewModel.advantages)
                }
                .padding(.top, Layout.contentTopInset)
                .padding(.bottom, Layout.sectionSpacing - Layout.pinnedTopPadding)
            }
        }
        // The header runs under the status bar like the mock; the bottom stays in the safe area.
        .ignoresSafeArea(edges: .top)
        .scrollBounceBasedOnSize()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            purchaseSection
                .padding(.top, Layout.pinnedTopPadding)
                .background(Color.backgroundPrimary.ignoresSafeArea(edges: [.horizontal, .bottom]))
        }
    }

    /// Everything scrolls, and the plans go before the advantages: on iPhone SE both prices are visible at once.
    /// The CTA stays at the bottom of the screen until its own place between the advantages and the conditions
    /// scrolls into view. Not a pinned `LazyVStack` footer: a lazy stack does not create
    /// the footer while the end of the section is far away, so at accessibility sizes there was no CTA.
    private func compactContent(height: CGFloat) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            ZStack(alignment: .top) {
                PaywallHeaderView()
                VStack(spacing: 0) {
                    PaywallTitleView()
                    plans
                        .padding(.horizontal, Layout.horizontalInset)
                        .padding(.vertical, Layout.sectionSpacing)
                    PaywallAdvantagesView(advantages: viewModel.advantages)
                        .padding(.bottom, Layout.sectionSpacing - Layout.productsSpacing)
                    purchaseButton
                        .padding(.horizontal, Layout.horizontalInset)
                        .padding(.top, Layout.productsSpacing)
                        .padding(.bottom, Layout.conditionsSpacing)
                        .background(Color.backgroundPrimary)
                        .kept(above: height - Layout.compactBottomInset, in: Self.compactSpace)
                    conditions
                        .padding(.horizontal, Layout.horizontalInset)
                        .padding(.bottom, Layout.bottomSpacing)
                    legalLinks
                }
                .padding(.top, Layout.contentTopInset)
            }
        }
        .ignoresSafeArea(edges: .top)
        .scrollBounceBasedOnSize()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: Layout.compactBottomInset)
                .background(Color.backgroundPrimary.ignoresSafeArea(edges: [.horizontal, .bottom]))
        }
        .coordinateSpace(name: Self.compactSpace)
    }

    private var purchaseSection: some View {
        VStack(spacing: Layout.bottomSpacing) {
            VStack(spacing: Layout.productsSpacing) {
                plans
                VStack(spacing: Layout.conditionsSpacing) {
                    purchaseButton
                    conditions
                }
            }
            .padding(.horizontal, Layout.horizontalInset)
            legalLinks
        }
    }

    private var plans: some View {
        VStack(spacing: Layout.cardsSpacing) {
            ForEach(viewModel.planOptions) { option in
                PlanCardView(option: option, isSelected: option.id == viewModel.selectedPlanID) {
                    withAnimation(Motion.selection) { viewModel.selectPlan(option.id) }
                }
            }
        }
        .disabled(!viewModel.canSelectPlan)
    }

    private var purchaseButton: some View {
        PurchaseButton(title: viewModel.ctaTitle, isLoading: viewModel.isPurchasing) {
            Task { await viewModel.purchase() }
        }
        .disabled(!viewModel.canPurchase)
    }

    private var legalLinks: some View {
        LegalLinksView(
            documents: viewModel.documents,
            isRestoring: viewModel.isRestoring,
            onRestore: { Task { await viewModel.restore() } },
            onSelect: viewModel.openDocument
        )
        .disabled(viewModel.isBusy)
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
    /// Moves the view up while its own place is below `bottom` in the coordinate space.
    func kept(above bottom: CGFloat, in space: String) -> some View {
        hidden().overlay {
            GeometryReader { proxy in
                offset(y: min(0, bottom - proxy.frame(in: .named(space)).maxY))
            }
        }
    }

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
