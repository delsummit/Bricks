import Foundation

enum L10n {
    enum Home {
        static var title: String { String(localized: "home.title") }
        static var subscriptionActive: String { String(localized: "home.status.active") }
        static var noSubscription: String { String(localized: "home.status.inactive") }
        static var openPaywall: String { String(localized: "home.open_paywall") }
    }

    enum Paywall {
        static var title: String { String(localized: "paywall.title") }
        static var subtitle: String { String(localized: "paywall.subtitle") }
        static var continueButton: String { String(localized: "paywall.cta.continue") }
        static var startTrialButton: String { String(localized: "paywall.cta.start_trial") }
        static var subscribedButton: String { String(localized: "paywall.cta.subscribed") }
        static var restore: String { String(localized: "paywall.restore") }
        static var renewalTerms: String { String(localized: "paywall.terms.renewal") }
        static var cancellationTerms: String { String(localized: "paywall.terms.cancellation") }
        static var close: String { String(localized: "paywall.close") }

        enum Advantage {
            static var piecesTitle: String { String(localized: "paywall.advantage.pieces.title") }
            static var piecesSubtitle: String { String(localized: "paywall.advantage.pieces.subtitle") }
            static var shippingTitle: String { String(localized: "paywall.advantage.shipping.title") }
            static var shippingSubtitle: String { String(localized: "paywall.advantage.shipping.subtitle") }
            static var guidesTitle: String { String(localized: "paywall.advantage.guides.title") }
            static var guidesSubtitle: String { String(localized: "paywall.advantage.guides.subtitle") }
            static var cancelTitle: String { String(localized: "paywall.advantage.cancel.title") }
            static var cancelSubtitle: String { String(localized: "paywall.advantage.cancel.subtitle") }
        }

        enum Plan {
            static var yearly: String { String(localized: "paywall.plan.yearly") }
            static var monthly: String { String(localized: "paywall.plan.monthly") }
            static var bestValue: String { String(localized: "paywall.plan.best_value") }

            static func pricePerMonth(_ price: String) -> String {
                String(localized: "paywall.plan.price_per_month \(price)")
            }

            static func savings(_ percent: String) -> String {
                String(localized: "paywall.plan.savings \(percent)")
            }

            static func trialThenMonthly(days: Int) -> String {
                String(localized: "paywall.plan.trial_then_monthly \(days)")
            }

            static func trialThenYearly(days: Int) -> String {
                String(localized: "paywall.plan.trial_then_yearly \(days)")
            }
        }
    }

    enum Alert {
        static var purchaseFailedTitle: String { String(localized: "alert.purchase_failed.title") }
        static var purchaseFailedMessage: String { String(localized: "alert.purchase_failed.message") }
        static var purchaseSucceededTitle: String { String(localized: "alert.purchase_succeeded.title") }
        static var purchaseSucceededMessage: String { String(localized: "alert.purchase_succeeded.message") }
        static var restoreSucceededTitle: String { String(localized: "alert.restore_succeeded.title") }
        static var restoreSucceededMessage: String { String(localized: "alert.restore_succeeded.message") }
        static var nothingToRestoreTitle: String { String(localized: "alert.nothing_to_restore.title") }
        static var nothingToRestoreMessage: String { String(localized: "alert.nothing_to_restore.message") }
        static var tryAgain: String { String(localized: "alert.try_again") }
        static var cancel: String { String(localized: "alert.cancel") }
        static var done: String { String(localized: "alert.done") }
        static var ok: String { String(localized: "alert.ok") }
    }

    enum Legal {
        static var termsOfUseTitle: String { String(localized: "legal.terms.title") }
        static var privacyPolicyTitle: String { String(localized: "legal.privacy.title") }
        static var termsOfUseBody: String { String(localized: "legal.terms.body") }
        static var privacyPolicyBody: String { String(localized: "legal.privacy.body") }

        static func updated(_ date: String) -> String {
            String(localized: "legal.updated \(date)")
        }
    }
}
