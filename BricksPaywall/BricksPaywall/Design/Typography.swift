import SwiftUI

enum Typography {
    private static let badgeSize: CGFloat = 10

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
    static let badge = Font.system(size: badgeSize, weight: .semibold)
}
