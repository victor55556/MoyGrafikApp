import SwiftUI

struct ShiftEditSheet: View {
    @Environment(ScheduleStore.self) private var store
    let dayNumber: Int
    let onDismiss: () -> Void

    @State private var durationHours: Int = 8
    @State private var startHour: Int = 9
    @State private var lunchHours: Double = 1.0

    private var endHour: Int {
        min(23, startHour + durationHours + Int(lunchHours.rounded()))
    }

    private var startTimeString: String {
        String(format: "%02d:00", startHour)
    }

    private var endTimeString: String {
        String(format: "%02d:00", endHour)
    }

    private var lunchText: String {
        if lunchHours.truncatingRemainder(dividingBy: 1) == 0 {
            return "Обед \(Int(lunchHours)) ч"
        } else {
            return String(format: "Обед %.1f ч", lunchHours).replacingOccurrences(of: ".", with: ",")
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Dimmed Scrim
            AppColors.scrim
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            // Frosted Bottom Sheet (Variation B1)
            VStack(spacing: AppSpacing.lg) {
                // Drag Handle
                Capsule()
                    .fill(AppColors.outlineVariant.opacity(0.8))
                    .frame(width: 36, height: 4)

                // Header
                HStack(alignment: .center, spacing: AppSpacing.md) {
                    Text(store.russianWeekdayAndDate(dayNumber: dayNumber))
                        .font(AppTypography.headlineMd)
                        .appTracking(-0.2)
                        .foregroundStyle(AppColors.onSurface)
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Text("×")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onSurface)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.white.opacity(0.9)))
                            .overlay(Circle().stroke(Color.white, lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                }

                // Centered Shift Duration Display with interactive +/- tap zones
                VStack(spacing: AppSpacing.xs) {
                    Text("ДЛИТЕЛЬНОСТЬ СМЕНЫ")
                        .font(AppTypography.labelXs)
                        .appTracking(0.6)
                        .foregroundStyle(AppColors.onSurfaceVariant)

                    HStack(spacing: AppSpacing.xl) {
                        Button {
                            if durationHours > 1 { durationHours -= 1 }
                        } label: {
                            Image(systemName: "minus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppColors.onSurfaceVariant)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(AppColors.futureSurface.opacity(0.8)))
                        }
                        .buttonStyle(.plain)

                        Text("\(durationHours) ч")
                            .font(AppTypography.stepperHours)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.bentoValue)
                            .frame(minWidth: 74)

                        Button {
                            if durationHours < 24 { durationHours += 1 }
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppColors.onSurfaceVariant)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(AppColors.futureSurface.opacity(0.8)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, AppSpacing.xs)

                // Frosted Horizontal Shift Timeline
                VStack(spacing: AppSpacing.sm) {
                    HStack {
                        Text(startTimeString)
                            .font(AppTypography.titleMd)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.onBlueSurface)

                        Spacer()

                        Text(lunchText)
                            .font(AppTypography.labelXs)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, AppSpacing.xs)
                            .background(Capsule().fill(Color.white.opacity(0.85)))

                        Spacer()

                        Text(endTimeString)
                            .font(AppTypography.titleMd)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.onBlueSurface)
                    }

                    // Timeline Track with Blue Bar & Two Circular Handles
                    GeometryReader { geo in
                        let trackWidth = max(1, geo.size.width)
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white)
                                .frame(height: 6)

                            Capsule()
                                .fill(AppColors.brandBlue)
                                .frame(width: trackWidth, height: 6)

                            HStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 14, height: 14)
                                    .overlay(Circle().stroke(AppColors.brandBlue, lineWidth: 2))
                                    .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)

                                Spacer()

                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 14, height: 14)
                                    .overlay(Circle().stroke(AppColors.brandBlue, lineWidth: 2))
                                    .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)
                            }
                        }
                        .frame(height: 16)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 2)
                                .onChanged { value in
                                    let ratio = min(max(value.location.x / trackWidth, 0.25), 1.0)
                                    let mapped = Int((ratio * 12).rounded())
                                    durationHours = max(4, min(16, mapped))
                                }
                        )
                    }
                    .frame(height: 16)
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                        .fill(AppColors.blueSurface.opacity(0.75))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                        .stroke(Color.white.opacity(0.95), lineWidth: 1)
                )
                .shadow(color: AppColors.brandBlue.opacity(0.06), radius: 12, x: 0, y: 4)

                // Two Text-Only Bottom Buttons Side-by-Side
                HStack(spacing: AppSpacing.sm) {
                    Button {
                        store.updateDay(month: 12, dayNumber: dayNumber, status: .off)
                        onDismiss()
                    } label: {
                        Text("Выходной")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onOffSurface)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppSpacing.md)
                            .background(Capsule().fill(AppColors.offSurface))
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.updateDay(
                            month: 12,
                            dayNumber: dayNumber,
                            status: .work(
                                hours: Double(durationHours),
                                startTime: startTimeString,
                                endTime: endTimeString,
                                lunchHours: lunchHours
                            )
                        )
                        onDismiss()
                    } label: {
                        Text("Сохранить")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppSpacing.md)
                            .background(
                                Capsule()
                                    .fill(AppColors.brandBlue)
                                    .shadow(color: AppColors.brandBlue.opacity(0.25), radius: 10, x: 0, y: 4)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, 34)
            .background(
                UnevenRoundedRectangle(
                    topLeadingRadius: AppRadius.sheet,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: AppRadius.sheet,
                    style: .continuous
                )
                .fill(.ultraThinMaterial)
                .overlay(
                    UnevenRoundedRectangle(
                        topLeadingRadius: AppRadius.sheet,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: AppRadius.sheet,
                        style: .continuous
                    )
                    .fill(Color.white.opacity(0.84))
                )
            )
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: AppRadius.sheet,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: AppRadius.sheet,
                    style: .continuous
                )
                .stroke(Color.white.opacity(0.96), lineWidth: 1)
            )
            .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.14), radius: 24, x: 0, y: -8)
            .ignoresSafeArea(edges: .bottom)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .onAppear {
            if let existing = store.day(month: 12, dayNumber: dayNumber) {
                if case .work(let h, _, _, let lunch) = existing.status {
                    durationHours = Int(h)
                    lunchHours = lunch
                } else {
                    durationHours = store.settings.defaultShiftHours
                    lunchHours = store.settings.lunchHours
                }
            }
        }
    }
}
