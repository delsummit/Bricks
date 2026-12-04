import SwiftUI

enum CornerRadius {
    static let card: CGFloat = 12
    static let badge: CGFloat = 6
}

enum Opacity {
    static let disabled: Double = 0.4
    static let pressed: Double = 0.8
}

enum Motion {
    private static let selectionDuration: Double = 0.2

    static let selection: Animation = .easeInOut(duration: selectionDuration)
}

enum HitTarget {
    static let minimum: CGFloat = 44
}
