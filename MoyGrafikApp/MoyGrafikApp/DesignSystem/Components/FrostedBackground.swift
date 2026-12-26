import SwiftUI

struct FrostedBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: colorScheme == .dark ? Color(hex: 0x0F172A) : AppColors.gradBlue, location: 0.0),
                .init(color: colorScheme == .dark ? Color(hex: 0x1E293B) : AppColors.gradMid, location: 0.5),
                .init(color: colorScheme == .dark ? Color(hex: 0x1F1D2B) : AppColors.gradPeach, location: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct FrostedCardModifier: ViewModifier {
    var cornerRadius: CGFloat = AppRadius.lg
    var opacity: Double = 0.80

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(Color.white.opacity(opacity * 0.72))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.92), lineWidth: 1)
            )
            .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.05), radius: 12, x: 0, y: 4)
    }
}

extension View {
    func frostedCard(cornerRadius: CGFloat = AppRadius.lg, opacity: Double = 0.80) -> some View {
        modifier(FrostedCardModifier(cornerRadius: cornerRadius, opacity: opacity))
    }
}
