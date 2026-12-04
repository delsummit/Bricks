import Foundation

extension Calendar {
    /// A publication date is a calendar day: Gregorian + GMT, independent of the device calendar and zone.
    /// Shared by whoever builds such a date and whoever prints it, so the two can never disagree by a day.
    static let publication: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()
}
