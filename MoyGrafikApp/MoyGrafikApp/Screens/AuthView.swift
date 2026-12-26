import SwiftUI

struct AuthView: View {
    @Environment(ScheduleStore.self) private var store

    var body: some View {
        ZStack {
            FrostedBackground()

            VStack(spacing: 0) {
                Spacer(minLength: AppSpacing.lg)

                // Top Tilted Mini-Calendar Preview Card (-3 deg)
                previewCard
                    .rotationEffect(.degrees(-3))
                    .padding(.horizontal, AppSpacing.xs)

                Spacer(minLength: AppSpacing.xl)

                // Bottom Welcome Copy, Actions & Legal Footer
                VStack(spacing: AppSpacing.xl) {
                    VStack(spacing: AppSpacing.sm) {
                        Text("Мой График")
                            .font(AppTypography.headlineLg)
                            .appTracking(-0.4)
                            .foregroundStyle(AppColors.onSurface)

                        Text("Синхронизация с Google-аккаунтом, чтобы не потерять историю смен")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 300)
                    }

                    VStack(spacing: AppSpacing.sm) {
                        // Primary White Button with Google G Logo
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) {
                                store.isAuthenticated = true
                            }
                        } label: {
                            HStack(spacing: AppSpacing.md) {
                                GoogleLogoView(size: 20)
                                Text("Войти через Google")
                                    .font(AppTypography.labelLg)
                                    .foregroundStyle(AppColors.onSurface)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .padding(.horizontal, AppSpacing.xl)
                            .background(
                                Capsule()
                                    .fill(Color.white)
                                    .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.10), radius: 12, x: 0, y: 4)
                            )
                        }
                        .buttonStyle(.plain)

                        // Secondary Outlined Button
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) {
                                store.isAuthenticated = true
                            }
                        } label: {
                            Text("Продолжить без аккаунта")
                                .font(AppTypography.labelLg)
                                .foregroundStyle(AppColors.onSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .padding(.horizontal, AppSpacing.xl)
                                .background(
                                    Capsule()
                                        .fill(.ultraThinMaterial)
                                        .overlay(
                                            Capsule()
                                                .fill(Color.white.opacity(0.45))
                                        )
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(AppColors.outlineVariant, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Продолжая, вы соглашаетесь с условиями сервиса")
                        .font(AppTypography.labelSm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, AppSpacing.xs)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.xxl)
            .padding(.bottom, AppSpacing.lg)
        }
    }

    private var previewCard: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                Text("Декабрь 2026")
                    .font(AppTypography.titleMd)
                    .appTracking(-0.1)
                    .foregroundStyle(AppColors.onSurface)
                Spacer()
                Text("176 ч")
                    .font(AppTypography.labelMd)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.onWorkSurface)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.xs)
                    .background(Capsule().fill(AppColors.workSurface))
            }

            VStack(spacing: AppSpacing.xs) {
                HStack(spacing: AppSpacing.xs) {
                    ForEach(["П", "В", "С", "Ч", "П", "С", "В"], id: \.self) { label in
                        let isWeekend = (label == "С" || label == "В") && false
                        Text(label)
                            .font(AppTypography.labelXs)
                            .foregroundStyle(isWeekend ? AppColors.onOffSurface : AppColors.onSurfaceVariant)
                            .frame(maxWidth: .infinity)
                    }
                }

                // 2-week grid: 14..20, 21..27
                let week1 = Array(14...20)
                let week2 = Array(21...27)

                HStack(spacing: AppSpacing.xs) {
                    ForEach(week1, id: \.self) { day in
                        let isOff = (day == 19 || day == 20)
                        Text("\(day)")
                            .font(AppTypography.labelMd)
                            .monospacedDigit()
                            .foregroundStyle(isOff ? AppColors.onOffSurface : AppColors.onWorkSurface)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppSpacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                    .fill(isOff ? AppColors.offSurface : AppColors.workSurface)
                            )
                    }
                }

                HStack(spacing: AppSpacing.xs) {
                    ForEach(week2, id: \.self) { day in
                        let isSelected = (day == 23)
                        let isWork = (day == 21 || day == 22)
                        Text("\(day)")
                            .font(AppTypography.labelMd)
                            .monospacedDigit()
                            .foregroundStyle(
                                isSelected ? AppColors.brandBlue :
                                (isWork ? AppColors.onWorkSurface : AppColors.onFutureSurface)
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppSpacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                    .fill(
                                        isSelected ? Color.white :
                                        (isWork ? AppColors.workSurface : AppColors.futureSurface)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                    .stroke(isSelected ? AppColors.brandBlue : Color.clear, lineWidth: 2)
                            )
                            .shadow(color: isSelected ? Color.black.opacity(0.06) : .clear, radius: 3, x: 0, y: 1)
                    }
                }
            }

            Text("✓ Смена отмечена · +8 ч")
                .font(AppTypography.labelMd)
                .monospacedDigit()
                .foregroundStyle(AppColors.onWorkSurface)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.xs)
                .background(Capsule().fill(AppColors.workSurface))
                .padding(.top, AppSpacing.xs)
        }
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                        .fill(Color.white.opacity(0.80))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                .stroke(Color.white, lineWidth: 1)
        )
        .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.10), radius: 20, x: 0, y: 10)
    }
}
