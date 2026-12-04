enum BillingPeriod {
    case month, year

    private static let monthsPerYear = 12

    var months: Int {
        switch self {
        case .month: 1
        case .year: Self.monthsPerYear
        }
    }
}
