import SwiftUI

struct CalendarView: View {
    @Environment(ScheduleStore.self) private var store
    @Binding var editingDayNumber: Int?
    @State private var showNotificationToast = false

    private var weekdayHeaders: [(label: String, isWeekend: Bool)] {
        if store.settings.firstDayOfWeek == .monday {
            return [("П", false), ("В", false), ("С", false), ("Ч", false), ("П", false), ("С", true), ("В", true)]
        } else {
            return [("В", true), ("П", false), ("В", false), ("С", false), ("Ч", false), ("П", false), ("С", true)]
        }
    }

    // Dec 1, 2026 is Tuesday (weekday index 1 in Mon-first, 2 in Sun-first)
    private var leadingEmptySlots: Int {
        store.settings.firstDayOfWeek == .monday ? 1 : 2
    }

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            // Header
            HStack(alignment: .center, spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("СРЕДА, 23 ДЕКАБРЯ")
                        .font(AppTypography.labelSm)
                        .appTracking(0.6)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                    Text("График месяца")
                        .font(AppTypography.headlineLg)
                        .appTracking(-0.4)
                        .foregroundStyle(AppColors.onSurface)
                }
                Spacer()
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showNotificationToast.toggle()
                    }
                } label: {
                    Image(systemName: "bell")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppColors.onSurface)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay(Circle().fill(Color.white.opacity(0.68)))
                        )
                        .overlay(Circle().stroke(Color.white, lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
                }
                .buttonStyle(.plain)
            }

            if showNotificationToast {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "bell.badge.fill")
                        .foregroundStyle(AppColors.brandBlue)
                    Text("Напоминание о смене сегодня в 20:00")
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.onSurface)
                    Spacer()
                    Button("Ок") {
                        withAnimation { showNotificationToast = false }
                    }
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.brandBlue)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .frostedCard(cornerRadius: AppRadius.md, opacity: 0.88)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // 3-Column KPI Bento Row
            HStack(spacing: AppSpacing.sm) {
                KpiBentoCard(
                    dotColor: AppColors.workDot,
                    title: "РАБОЧИЕ",
                    value: "\(store.decemberWorkDaysCount)"
                )
                KpiBentoCard(
                    dotColor: AppColors.offDot,
                    title: "ВЫХОДНЫЕ",
                    value: "\(store.decemberOffDaysCount)"
                )
                KpiBentoCard(
                    dotColor: AppColors.brandBlue,
                    title: "ЧАСЫ",
                    value: "\(store.decemberTotalHours)"
                )
            }

            // Month Header & Shift Time Pill
            HStack(alignment: .center, spacing: AppSpacing.md) {
                Text("Декабрь 2026")
                    .font(AppTypography.headlineMd)
                    .appTracking(-0.2)
                    .foregroundStyle(AppColors.onSurface)
                Spacer()
                Button {
                    editingDayNumber = store.selectedDayNumber
                } label: {
                    Text("\(store.settings.shiftStartTime) – \(store.settings.shiftEndTime)")
                        .font(AppTypography.labelMd)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.onSurface)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(Capsule().fill(Color.white.opacity(0.68)))
                        )
                        .overlay(Capsule().stroke(Color.white, lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
                }
                .buttonStyle(.plain)
            }

            // 7-Column Calendar Grid (Directly on gradient, no card container)
            VStack(spacing: AppSpacing.sm) {
                // Weekday Headers
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 7), spacing: AppSpacing.sm) {
                    ForEach(Array(weekdayHeaders.enumerated()), id: \.offset) { _, header in
                        Text(header.label)
                            .font(AppTypography.labelSm)
                            .foregroundStyle(header.isWeekend ? AppColors.onOffSurface : AppColors.onSurfaceVariant)
                    }
                }

                // Day Tiles
                let decDays = store.decemberDays
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 7), spacing: AppSpacing.sm) {
                    ForEach(0..<leadingEmptySlots, id: \.self) { _ in
                        Color.clear
                            .frame(maxWidth: .infinity)
                            .frame(height: 68)
                    }

                    ForEach(decDays) { dayItem in
                        let isSelected = dayItem.day == store.selectedDayNumber
                        Button {
                            store.selectedDayNumber = dayItem.day
                            editingDayNumber = dayItem.day
                        } label: {
                            CalendarDayTile(day: dayItem, isSelected: isSelected)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Spacer(minLength: 0)

            // Legend Row Below Calendar
            HStack(spacing: AppSpacing.sm) {
                HStack(spacing: AppSpacing.md) {
                    HStack(spacing: AppSpacing.xs) {
                        Circle()
                            .fill(AppColors.workDot)
                            .frame(width: 10, height: 10)
                        Text("Рабочие · \(store.decemberWorkDaysCount)")
                            .font(AppTypography.labelMd)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.onSurface)
                    }
                    HStack(spacing: AppSpacing.xs) {
                        Circle()
                            .fill(AppColors.offDot)
                            .frame(width: 10, height: 10)
                        Text("Выходные · \(store.decemberOffDaysCount)")
                            .font(AppTypography.labelMd)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.onSurface)
                    }
                }

                Spacer(minLength: AppSpacing.xs)

                Text("Серия: \(store.currentWorkStreak) рабочих дн.")
                    .font(AppTypography.labelMd)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.onSurface)
                    .lineLimit(1)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(Capsule().fill(Color.white.opacity(0.68)))
                    )
                    .overlay(Capsule().stroke(Color.white, lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.md)
        .padding(.bottom, 86) // Space for floating LiquidGlassTabBar
    }
}

private struct CalendarDayTile: View {
    let day: ShiftDay
    let isSelected: Bool

    private var backgroundColor: Color {
        if isSelected {
            return Color.white
        }
        switch day.status {
        case .work: return AppColors.workSurface
        case .off: return AppColors.offSurface
        case .future: return AppColors.futureSurface.opacity(0.85)
        }
    }

    private var foregroundColor: Color {
        if isSelected {
            return AppColors.brandBlue
        }
        switch day.status {
        case .work: return AppColors.onWorkSurface
        case .off: return AppColors.onOffSurface
        case .future: return AppColors.onFutureSurface
        }
    }

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("\(day.day)")
                .font(AppTypography.titleMd)
                .monospacedDigit()
            Text(day.status.tileSublabel)
                .font(AppTypography.labelXs)
                .monospacedDigit()
                .lineLimit(1)
        }
        .foregroundStyle(foregroundColor)
        .frame(maxWidth: .infinity)
        .frame(height: 68)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(backgroundColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(isSelected ? AppColors.brandBlue : Color.clear, lineWidth: 2)
        )
        .shadow(color: isSelected ? Color.black.opacity(0.06) : .clear, radius: 4, x: 0, y: 2)
    }
}
