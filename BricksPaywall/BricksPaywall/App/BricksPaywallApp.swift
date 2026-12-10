//
//  BricksPaywallApp.swift
//  BricksPaywall
//
//  Created by Rostyslav Mukoida on 04/12/2026.
//

import SwiftUI

@main
struct BricksPaywallApp: App {
    /// First attempt fails, the retry succeeds: shows the error and the success state in one session.
    private static let purchaseScript: [PurchaseOutcome] = [.failure, .success]

    // Owned by the app, not by a window: the subscription outlives the paywall and is shared by all iPad windows.
    private let purchaseService = StubPurchaseService(script: Self.purchaseScript)

    var body: some Scene {
        WindowGroup {
            HomeView(viewModel: HomeViewModel(
                plans: SubscriptionPlan.catalog,
                purchaseService: purchaseService,
                documentService: StubLegalDocumentService(),
                haptics: HapticsEngine(),
                priceFormatter: PriceFormatter(locale: StubStorefront.locale),
                percentFormatter: PercentFormatter(locale: StubStorefront.locale)
            ))
            // The design is light-only and the hero photo has a white background.
            .preferredColorScheme(.light)
        }
    }
}
