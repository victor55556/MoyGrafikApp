import SwiftUI

struct SettingsView: View {
    @Environment(ScheduleStore.self) private var store
    @Binding var showProfileSheet: Bool
    @Binding var showPeriodSheet: Bool
    @Binding var showExportView: Bool

    var body: some View {
        @Bindable var bindableStore = store

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.md) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("ПРОФИЛЬ И ГРАФИК")
                            .font(AppTypography.labelSm)
                            .appTracking(0.6)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                        Text("Настройки")
                            .font(AppTypography.headlineLg)
                            .appTracking(-0.4)
                            .foregroundStyle(AppColors.onSurface)
                    }
                    Spacer()
                }

                // Profile Card
                Button {
                    showProfileSheet = true
                } label: {
                    HStack(spacing: AppSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(AppColors.blueSurface)
                                .frame(width: 48, height: 48)
                            Text(store.settings.initials)
                                .font(AppTypography.headlineMd)
                                .foregroundStyle(AppColors.brandBlue)
                        }

                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            Text(store.settings.userName)
                                .font(AppTypography.titleMd)
                                .foregroundStyle(AppColors.onSurface)
                            Text("График \(store.settings.scheduleTemplate.rawValue) · \(store.settings.shiftStartTime) – \(store.settings.shiftEndTime)")
                                .font(AppTypography.labelMd)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.onSurfaceVariant)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppColors.onSurfaceVariant)
                    }
                    .padding(AppSpacing.lg)
                    .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)
                }
                .buttonStyle(.plain)

                // Section: РАБОЧИЙ ГРАФИК
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("РАБОЧИЙ ГРАФИК")
                        .font(AppTypography.labelXs)
                        .appTracking(0.6)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .padding(.horizontal, AppSpacing.xs)

                    VStack(spacing: 0) {
                        stepperRow(
                            title: "Норма часов",
                            valueText: "\(store.settings.normHours) ч",
                            onMinus: {
                                store.settings.normHours = max(80, store.settings.normHours - 8)
                            },
                            onPlus: {
                                store.settings.normHours = min(240, store.settings.normHours + 8)
                            }
                        )

                        divider

                        stepperRow(
                            title: "Длительность смены",
                            valueText: "\(store.settings.defaultShiftHours) ч",
                            onMinus: {
                                store.settings.defaultShiftHours = max(4, store.settings.defaultShiftHours - 1)
                            },
                            onPlus: {
                                store.settings.defaultShiftHours = min(24, store.settings.defaultShiftHours + 1)
                            }
                        )

                        divider

                        stepperRow(
                            title: "Время обеда",
                            valueText: formatLunch(store.settings.lunchHours),
                            onMinus: {
                                store.settings.lunchHours = max(0, store.settings.lunchHours - 0.5)
                            },
                            onPlus: {
                                store.settings.lunchHours = min(3, store.settings.lunchHours + 0.5)
                            }
                        )

                        divider

                        HStack {
                            Text("Первый день")
                                .font(AppTypography.bodyMd)
                                .foregroundStyle(AppColors.onSurface)
                            Spacer()
                            HStack(spacing: AppSpacing.xs) {
                                ForEach(FirstDayOfWeek.allCases) { option in
                                    let isActive = store.settings.firstDayOfWeek == option
                                    Button {
                                        withAnimation(.easeOut(duration: 0.14)) {
                                            store.settings.firstDayOfWeek = option
                                        }
                                    } label: {
                                        Text(option.rawValue)
                                            .font(AppTypography.labelMd)
                                            .foregroundStyle(isActive ? Color.white : AppColors.onSurface)
                                            .padding(.horizontal, AppSpacing.md)
                                            .padding(.vertical, 6)
                                            .background(
                                                Capsule()
                                                    .fill(isActive ? AppColors.brandBlue : Color.clear)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(AppSpacing.xs)
                            .background(Capsule().fill(AppColors.futureSurface))
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                    }
                    .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)
                }

                // Section: УВЕДОМЛЕНИЯ И ТЕМА
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("УВЕДОМЛЕНИЯ И ТЕМА")
                        .font(AppTypography.labelXs)
                        .appTracking(0.6)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .padding(.horizontal, AppSpacing.xs)

                    VStack(spacing: 0) {
                        HStack {
                            Text("Напоминание в 20:00")
                                .font(AppTypography.bodyMd)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.onSurface)
                            Spacer()
                            PillToggleSwitch(isOn: $bindableStore.settings.reminderEnabled)
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.md)

                        divider

                        HStack {
                            Text("AI-подсказки баланса")
                                .font(AppTypography.bodyMd)
                                .foregroundStyle(AppColors.onSurface)
                            Spacer()
                            PillToggleSwitch(isOn: $bindableStore.settings.aiInsightsEnabled)
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.md)

                        divider

                        HStack(spacing: AppSpacing.sm) {
                            Text("Тема приложения")
                                .font(AppTypography.bodyMd)
                                .foregroundStyle(AppColors.onSurface)
                                .lineLimit(1)
                            Spacer()
                            HStack(spacing: AppSpacing.xs) {
                                ForEach(AppThemeOption.allCases) { option in
                                    let isActive = store.settings.theme == option
                                    Button {
                                        withAnimation(.easeOut(duration: 0.14)) {
                                            store.settings.theme = option
                                        }
                                    } label: {
                                        Text(option.rawValue)
                                            .font(AppTypography.labelSm)
                                            .foregroundStyle(isActive ? Color.white : AppColors.onSurface)
                                            .padding(.horizontal, AppSpacing.sm)
                                            .padding(.vertical, 6)
                                            .background(
                                                Capsule()
                                                    .fill(isActive ? AppColors.brandBlue : Color.clear)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(AppSpacing.xs)
                            .background(Capsule().fill(AppColors.futureSurface))
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                    }
                    .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)
                }

                // Section: РАСЧЁТ И ЭКСПОРТ
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("РАСЧЁТ И ЭКСПОРТ")
                        .font(AppTypography.labelXs)
                        .appTracking(0.6)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .padding(.horizontal, AppSpacing.xs)

                    VStack(spacing: 0) {
                        Button {
                            showPeriodSheet = true
                        } label: {
                            HStack {
                                Text("Период подсчёта")
                                    .font(AppTypography.bodyMd)
                                    .foregroundStyle(AppColors.onSurface)
                                Spacer()
                                HStack(spacing: AppSpacing.xs) {
                                    Text("С \(store.settings.periodStartDay) по \(store.settings.periodEndDay) число")
                                        .font(AppTypography.labelMd)
                                        .monospacedDigit()
                                        .foregroundStyle(AppColors.onSurfaceVariant)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(AppColors.onSurfaceVariant)
                                }
                            }
                            .padding(.horizontal, AppSpacing.lg)
                            .padding(.vertical, AppSpacing.md)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        divider

                        Button {
                            showExportView = true
                        } label: {
                            HStack {
                                Text("Экспорт отчёта (PDF / CSV)")
                                    .font(AppTypography.bodyMd)
                                    .foregroundStyle(AppColors.onSurface)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                            .padding(.horizontal, AppSpacing.lg)
                            .padding(.vertical, AppSpacing.md)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, 92)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.outlineVariant.opacity(0.4))
            .frame(height: 1)
    }

    private func stepperRow(
        title: String,
        valueText: String,
        onMinus: @escaping () -> Void,
        onPlus: @escaping () -> Void
    ) -> some View {
        HStack {
            Text(title)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
            Spacer()
            HStack(spacing: AppSpacing.sm) {
                Button(action: onMinus) {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
                }
                .buttonStyle(.plain)

                Text(valueText)
                    .font(AppTypography.labelMd)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.onSurface)
                    .frame(minWidth: 38)

                Button(action: onPlus) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(AppSpacing.xs)
            .background(Capsule().fill(AppColors.futureSurface))
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
    }

    private func formatLunch(_ hours: Double) -> String {
        if hours.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(hours)) ч"
        } else {
            return String(format: "%.1f ч", hours).replacingOccurrences(of: ".", with: ",")
        }
    }
}
