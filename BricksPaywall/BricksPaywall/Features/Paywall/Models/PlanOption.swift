/// Display model of a plan card, built by the view model.
struct PlanOption: Identifiable, Equatable {
    let id: SubscriptionPlan.ID
    let title: String
    let badge: String?
    let details: [String]
    let price: String
}
