import SwiftUI

enum AppColors {
    // Brand & Semantic
    static let brandBlue = Color(hex: 0x2563EB)
    static let lightPrimary = Color(hex: 0x004AC6)
    static let lightOnPrimary = Color.white

    // Work Shift
    static let workSurface = Color(hex: 0xE6F7EC)
    static let onWorkSurface = Color(hex: 0x006E2D)
    static let workDot = Color(hex: 0x16A34A)

    // Off Day
    static let offSurface = Color(hex: 0xFFEDE7)
    static let onOffSurface = Color(hex: 0x973400)
    static let offDot = Color(hex: 0xEA580C)

    // Blue Accent Surface
    static let blueSurface = Color(hex: 0xEBF2FF)
    static let onBlueSurface = Color(hex: 0x1D4ED8)
    static let blueBorder = Color(hex: 0xBFDBFE)

    // Future / Neutral Day
    static let futureSurface = Color(hex: 0xF1F5F9)
    static let onFutureSurface = Color(hex: 0x627188)

    // Atmospheric Daylight Gradient
    static let gradBlue = Color(hex: 0xE8F1FF)
    static let gradMid = Color(hex: 0xF5F6FA)
    static let gradPeach = Color(hex: 0xFFEDE4)

    // Light Surfaces & Text
    static let background = Color(hex: 0xF8F9FF)
    static let onBackground = Color(hex: 0x0B1C30)
    static let surface = Color.white
    static let surfaceContainerLow = Color(hex: 0xEFF4FF)
    static let onSurface = Color(hex: 0x0B1C30)
    static let onSurfaceVariant = Color(hex: 0x434655)
    static let outline = Color(hex: 0x737686)
    static let outlineVariant = Color(hex: 0xCBD5E1)

    // Bento & Dock Specific
    static let bentoLabel = Color(hex: 0x526075)
    static let bentoValue = Color(hex: 0x0F172A)
    static let tabInactive = Color(hex: 0x5B6B80)
    static let tabLensInactive = Color(hex: 0x4E5E73)
    static let chartAxis = Color(hex: 0x64748B)
    static let scrim = Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.28)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
