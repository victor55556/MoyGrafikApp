import SwiftUI

struct ProfileEditSheet: View {
    @Environment(ScheduleStore.self) private var store
    let onDismiss: () -> Void

    @State private var name: String = ""
    @State private var template: ScheduleTemplate = .fiveTwo

    var body: some View {
        ZStack {
            AppColors.scrim
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: AppSpacing.sm) {
                Capsule()
                    .fill(AppColors.outlineVariant.opacity(0.8))
                    .frame(width: 36, height: 4)

                HStack {
                    Text("Редактировать профиль")
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.onSurface)
                    Spacer()
                }
                .padding(.top, AppSpacing.xs)

                // Name Input
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "person")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                    TextField("Имя пользователя", text: $name)
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurface)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(AppColors.futureSurface.opacity(0.85))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: 1)
                )

                // Schedule Chips
                HStack(spacing: AppSpacing.xs) {
                    ForEach(ScheduleTemplate.allCases) { item in
                        let isActive = template == item
                        Button {
                            withAnimation(.easeOut(duration: 0.14)) {
                                template = item
                            }
                        } label: {
                            Text(item.rawValue)
                                .font(AppTypography.labelMd)
                                .foregroundStyle(isActive ? Color.white : AppColors.onSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(isActive ? AppColors.brandBlue : AppColors.futureSurface)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, AppSpacing.xs)

                // Save Button
                Button {
                    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        store.settings.userName = trimmed
                    }
                    store.settings.scheduleTemplate = template
                    onDismiss()
                } label: {
                    Text("Сохранить")
                        .font(AppTypography.labelLg)
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(
                            Capsule()
                                .fill(AppColors.brandBlue)
                                .shadow(color: AppColors.brandBlue.opacity(0.20), radius: 6, x: 0, y: 2)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, AppSpacing.xs)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .fill(Color.white.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .stroke(Color.white, lineWidth: 1)
            )
            .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.10), radius: 24, x: 0, y: 10)
            .padding(.horizontal, AppSpacing.lg)
            .transition(.scale(scale: 0.96).combined(with: .opacity))
        }
        .onAppear {
            name = store.settings.userName
            template = store.settings.scheduleTemplate
        }
    }
}

struct PeriodSettingsSheet: View {
    @Environment(ScheduleStore.self) private var store
    let onDismiss: () -> Void

    @State private var startDay: Int = 23
    @State private var endDay: Int = 22
    @State private var activePreset: Int = 0 // 0: 23-22, 1: 1-31, 2: custom

    var body: some View {
        ZStack {
            AppColors.scrim
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: AppSpacing.sm) {
                Capsule()
                    .fill(AppColors.outlineVariant.opacity(0.8))
                    .frame(width: 36, height: 4)

                HStack {
                    Text("Период подсчёта")
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.onSurface)
                    Spacer()
                }
                .padding(.top, AppSpacing.xs)

                // Presets
                HStack(spacing: AppSpacing.xs) {
                    presetButton(title: "С 23 по 22", index: 0, start: 23, end: 22)
                    presetButton(title: "1 – 31", index: 1, start: 1, end: 31)
                    presetButton(title: "Свой", index: 2, start: 15, end: 14)
                }

                // Two-Column Day Pickers
                HStack(spacing: AppSpacing.sm) {
                    dayPickerCard(label: "С числа", value: $startDay)
                    dayPickerCard(label: "По число", value: $endDay)
                }
                .padding(.top, AppSpacing.xs)

                Button {
                    store.settings.periodStartDay = startDay
                    store.settings.periodEndDay = endDay
                    onDismiss()
                } label: {
                    Text("Применить")
                        .font(AppTypography.labelLg)
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(
                            Capsule()
                                .fill(AppColors.brandBlue)
                                .shadow(color: AppColors.brandBlue.opacity(0.20), radius: 6, x: 0, y: 2)
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, AppSpacing.xs)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .fill(Color.white.opacity(0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .stroke(Color.white, lineWidth: 1)
            )
            .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.10), radius: 24, x: 0, y: 10)
            .padding(.horizontal, AppSpacing.lg)
            .transition(.scale(scale: 0.96).combined(with: .opacity))
        }
        .onAppear {
            startDay = store.settings.periodStartDay
            endDay = store.settings.periodEndDay
            if startDay == 23 && endDay == 22 {
                activePreset = 0
            } else if startDay == 1 && endDay == 31 {
                activePreset = 1
            } else {
                activePreset = 2
            }
        }
    }

    private func presetButton(title: String, index: Int, start: Int, end: Int) -> some View {
        let isActive = activePreset == index
        return Button {
            withAnimation(.easeOut(duration: 0.14)) {
                activePreset = index
                startDay = start
                endDay = end
            }
        } label: {
            Text(title)
                .font(AppTypography.labelMd)
                .foregroundStyle(isActive ? Color.white : AppColors.onSurface)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isActive ? AppColors.brandBlue : AppColors.futureSurface)
                )
        }
        .buttonStyle(.plain)
    }

    private func dayPickerCard(label: String, value: Binding<Int>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(AppTypography.labelXs)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                Text("\(value.wrappedValue)")
                    .font(AppTypography.headlineMd)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.onBlueSurface)
            }
            Spacer()
            HStack(spacing: AppSpacing.xs) {
                Button {
                    value.wrappedValue = max(1, value.wrappedValue - 1)
                    activePreset = 2
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
                }
                .buttonStyle(.plain)

                Button {
                    value.wrappedValue = min(31, value.wrappedValue + 1)
                    activePreset = 2
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(AppColors.blueSurface.opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(Color.white, lineWidth: 1)
        )
    }
}
