import SwiftUI

enum Typography {
    /// 34/41 Bold, the system large-title look.
    static let documentTitle = Font.largeTitle.bold()
    /// 22/28 Bold.
    static let screenTitle = Font.title2.bold()
    /// 15/20 Regular.
    static let body = Font.subheadline
    /// 15/20 Semibold.
    static let bodyEmphasized = Font.subheadline.weight(.semibold)
    /// 17/22 Semibold.
    static let headline = Font.headline
    /// 13/18 Regular.
    static let footnote = Font.footnote
    /// 12/16 Regular.
    static let caption = Font.caption
    /// 10/14 Semibold; no text style is that small.
    static let badgeSize: CGFloat = 10
    /// Badge font at a (Dynamic Type scaled) point size.
    static func badge(size: CGFloat) -> Font { .system(size: size, weight: .semibold) }
}
