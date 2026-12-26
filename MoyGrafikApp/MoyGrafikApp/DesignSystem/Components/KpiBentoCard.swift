import SwiftUI

struct KpiBentoCard: View {
    let dotColor: Color
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.xs) {
                Circle()
                    .fill(dotColor)
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(AppTypography.kpiLabel)
                    .appTracking(0.5)
                    .foregroundStyle(AppColors.bentoLabel)
                    .lineLimit(1)
            }
            Text(value)
                .font(AppTypography.kpiValue)
                .monospacedDigit()
                .foregroundStyle(AppColors.bentoValue)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                        .fill(Color.white.opacity(0.68))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(Color.white.opacity(0.90), lineWidth: 1)
        )
        .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.05), radius: 12, x: 0, y: 4)
    }
}

struct PillToggleSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            withAnimation(.easeOut(duration: 0.14)) {
                isOn.toggle()
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? AppColors.brandBlue : AppColors.outlineVariant)
                    .frame(width: 44, height: 24)
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .shadow(color: Color.black.opacity(0.12), radius: 2, x: 0, y: 1)
                    .padding(4)
            }
        }
        .buttonStyle(.plain)
    }
}
