import SwiftUI

private enum HexChannel {
    static let redShift: UInt32 = 16
    static let greenShift: UInt32 = 8
    static let mask: UInt32 = 0xFF
    static let maxValue: Double = 255
}

extension Color {
    /// sRGB color from a `0xRRGGBB` literal, fully opaque.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> HexChannel.redShift) & HexChannel.mask) / HexChannel.maxValue,
            green: Double((hex >> HexChannel.greenShift) & HexChannel.mask) / HexChannel.maxValue,
            blue: Double(hex & HexChannel.mask) / HexChannel.maxValue,
            opacity: 1
        )
    }

    /// Color that resolves to `dark` in dark mode and to `light` otherwise.
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor(light: UIColor(light), dark: UIColor(dark)))
    }
}

private extension UIColor {
    convenience init(light: UIColor, dark: UIColor) {
        self.init { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? dark : light
        }
    }
}
