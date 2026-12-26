import SwiftUI
import UIKit

struct ExportPeriodView: View {
    @Environment(ScheduleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var shareURL: URL?
    @State private var showShareSheet = false

    private var periodDays: [ShiftDay] {
        store.exportPeriodDays
    }

    var body: some View {
        ZStack {
            FrostedBackground()

            VStack(spacing: AppSpacing.md) {
                // Header: Back Button + Centered Title
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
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

                    Spacer()

                    Text("Экспорт \(store.settings.periodStartDay) → \(store.settings.periodEndDay)")
                        .font(AppTypography.headlineMd)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.onSurface)

                    Spacer()

                    Color.clear.frame(width: 44, height: 44)
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: AppSpacing.md) {
                        // Period Pill & Big Summary
                        VStack(spacing: AppSpacing.sm) {
                            Text("\(store.settings.periodStartDay) ноя – \(store.settings.periodEndDay) дек 2026")
                                .font(AppTypography.labelMd)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.onBlueSurface)
                                .padding(.horizontal, AppSpacing.md)
                                .padding(.vertical, AppSpacing.xs)
                                .background(Capsule().fill(AppColors.blueSurface))

                            VStack(spacing: AppSpacing.xs) {
                                Text("\(store.exportTotalHours) ч")
                                    .font(AppTypography.headlineLg)
                                    .monospacedDigit()
                                    .foregroundStyle(AppColors.onSurface)
                                Text("\(store.exportWorkDaysCount) рабочих дня · \(store.exportOffDaysCount) выходных")
                                    .font(AppTypography.bodyMd)
                                    .monospacedDigit()
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }
                        .padding(.vertical, AppSpacing.xs)

                        // Calendar of Hours Card
                        VStack(spacing: AppSpacing.md) {
                            HStack {
                                Text("Календарь часов")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSurface)
                                Spacer()
                                Text(String(format: "%.1f ч/день", store.exportAverageHours))
                                    .font(AppTypography.labelMd)
                                    .monospacedDigit()
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }

                            // Weekday Headers
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.xs), count: 7), spacing: AppSpacing.xs) {
                                ForEach(Array(["П", "В", "С", "Ч", "П", "С", "В"].enumerated()), id: \.offset) { idx, label in
                                    Text(label)
                                        .font(AppTypography.labelXs)
                                        .foregroundStyle(idx >= 5 ? AppColors.onOffSurface : AppColors.onSurfaceVariant)
                                }
                            }

                            // 30-day mini-grid (Nov 23..30 + Dec 1..22)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.xs), count: 7), spacing: AppSpacing.xs) {
                                ForEach(periodDays) { dayItem in
                                    let isDecFirst = (dayItem.month == 12 && dayItem.day == 1)
                                    let isWork = dayItem.status.isWork
                                    VStack(spacing: 1) {
                                        Text("\(dayItem.day)")
                                            .font(AppTypography.labelMd)
                                            .monospacedDigit()
                                        Text(dayItem.status.compactSublabel)
                                            .font(AppTypography.labelXs)
                                            .monospacedDigit()
                                    }
                                    .foregroundStyle(isWork ? AppColors.onWorkSurface : AppColors.onOffSurface)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                            .fill(isWork ? AppColors.workSurface : AppColors.offSurface)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                            .stroke(isDecFirst ? AppColors.brandBlue.opacity(0.35) : Color.clear, lineWidth: 1)
                                    )
                                }
                            }
                        }
                        .padding(AppSpacing.lg)
                        .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)

                        // 2-Column Period Breakdown Row
                        HStack(spacing: AppSpacing.sm) {
                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("НОЯБРЬ (\(store.settings.periodStartDay)–30)")
                                    .font(AppTypography.labelXs)
                                    .appTracking(0.5)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                                Text("\(store.exportNovWorkDays) дн · \(store.exportNovHours) ч")
                                    .font(AppTypography.titleMd)
                                    .monospacedDigit()
                                    .foregroundStyle(AppColors.onSurface)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(AppSpacing.md)
                            .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)

                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("ДЕКАБРЬ (01–\(store.settings.periodEndDay))")
                                    .font(AppTypography.labelXs)
                                    .appTracking(0.5)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                                Text("\(store.exportDecWorkDays) дн · \(store.exportDecHours) ч")
                                    .font(AppTypography.titleMd)
                                    .monospacedDigit()
                                    .foregroundStyle(AppColors.onSurface)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(AppSpacing.md)
                            .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)
                        }
                    }
                }

                // Bottom Action Bar
                HStack(spacing: AppSpacing.sm) {
                    Button {
                        if let url = generatePDFReport() {
                            shareURL = url
                            showShareSheet = true
                        }
                    } label: {
                        HStack(spacing: AppSpacing.sm) {
                            Image(systemName: "arrow.down.to.line")
                                .font(.system(size: 15, weight: .semibold))
                            Text("Скачать PDF")
                                .font(AppTypography.labelLg)
                        }
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(AppColors.brandBlue)
                                .shadow(color: AppColors.brandBlue.opacity(0.25), radius: 10, x: 0, y: 4)
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        if let url = generateCSVReport() {
                            shareURL = url
                            showShareSheet = true
                        }
                    } label: {
                        Text("CSV")
                            .font(AppTypography.labelLg)
                            .foregroundStyle(AppColors.onSurface)
                            .padding(.horizontal, AppSpacing.xl)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.85))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(AppColors.outlineVariant, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, AppSpacing.xs)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, AppSpacing.lg)
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareURL {
                ActivityShareSheet(items: [shareURL])
            }
        }
    }

    private func generateCSVReport() -> URL? {
        var csv = "Дата,Статус,Часы\n"
        for day in periodDays {
            let statusText = day.status.isWork ? "Рабочий" : (day.status.isOff ? "Выходной" : "Не запланирован")
            csv += "\(day.id),\(statusText),\(Int(day.status.hours))\n"
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MoyGrafik_23_22.csv")
        try? csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func generatePDFReport() -> URL? {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 22),
                .foregroundColor: UIColor(red: 11/255, green: 28/255, blue: 48/255, alpha: 1)
            ]
            let bodyAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: UIColor(red: 67/255, green: 70/255, blue: 85/255, alpha: 1)
            ]

            "Мой График — Отчёт за период \(store.settings.periodStartDay) ноя – \(store.settings.periodEndDay) дек 2026"
                .draw(at: CGPoint(x: 40, y: 40), withAttributes: titleAttr)

            "Сотрудник: \(store.settings.userName) (\(store.settings.scheduleTemplate.rawValue))"
                .draw(at: CGPoint(x: 40, y: 78), withAttributes: bodyAttr)

            "Итого часов: \(store.exportTotalHours) ч · Рабочих дней: \(store.exportWorkDaysCount) · Выходных: \(store.exportOffDaysCount)"
                .draw(at: CGPoint(x: 40, y: 102), withAttributes: bodyAttr)

            var y: CGFloat = 140
            for day in periodDays {
                let statusText = day.status.isWork ? "Рабочий (\(Int(day.status.hours)) ч)" : "Выходной"
                "\(day.id) — \(statusText)".draw(at: CGPoint(x: 40, y: y), withAttributes: bodyAttr)
                y += 20
                if y > 790 {
                    ctx.beginPage()
                    y = 40
                }
            }
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MoyGrafik_23_22.pdf")
        try? data.write(to: url)
        return url
    }
}

private struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
