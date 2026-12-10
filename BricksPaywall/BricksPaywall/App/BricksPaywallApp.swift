//
//  BricksPaywallApp.swift
//  BricksPaywall
//
//  Created by Rostyslav Mukoida on 04/12/2026.
//

import os
import SwiftUI

@main
struct BricksPaywallApp: App {
    var body: some Scene {
        WindowGroup {
            PaywallView(viewModel: PaywallViewModel(
                plans: SubscriptionPlan.catalog,
                purchaseService: StubPurchaseService(script: Self.purchaseScript),
                documentService: StubLegalDocumentService(),
                haptics: HapticsEngine(),
                priceFormatter: PriceFormatter(locale: StubStorefront.locale),
                percentFormatter: PercentFormatter(locale: StubStorefront.locale),
                // Stub: the app has no screen behind the paywall.
                onClose: { Self.logger.info("Paywall closed") }
            ))
            // The design is light-only and the hero photo has a white background.
            .preferredColorScheme(.light)
        }
    }

    /// First attempt fails, the retry succeeds: shows the error and the success state in one session.
    private static let purchaseScript: [PurchaseOutcome] = [.failure, .success]
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "", category: "Paywall")
}
