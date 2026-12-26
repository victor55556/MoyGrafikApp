import SwiftUI

enum AppTypography {
    static let stepperHours = Font.system(size: 32, weight: .bold, design: .default)
    static let headlineLg = Font.system(size: 24, weight: .bold, design: .default)
    static let kpiValue = Font.system(size: 22, weight: .bold, design: .default)
    static let headlineMd = Font.system(size: 18, weight: .bold, design: .default)
    static let titleMd = Font.system(size: 16, weight: .semibold, design: .default)
    static let bodyMd = Font.system(size: 14, weight: .medium, design: .default)
    static let labelLg = Font.system(size: 13, weight: .semibold, design: .default)
    static let labelMd = Font.system(size: 12, weight: .semibold, design: .default)
    static let labelSm = Font.system(size: 12, weight: .semibold, design: .default)
    static let labelXs = Font.system(size: 12, weight: .semibold, design: .default)
    static let chartBadge = Font.system(size: 10.5, weight: .bold, design: .default)
    static let kpiLabel = Font.system(size: 10, weight: .semibold, design: .default)
}

struct TrackingModifier: ViewModifier {
    let tracking: CGFloat
    func body(content: Content) -> some View {
        content.tracking(tracking)
    }
}

extension View {
    func appTracking(_ value: CGFloat) -> some View {
        modifier(TrackingModifier(tracking: value))
    }
}
