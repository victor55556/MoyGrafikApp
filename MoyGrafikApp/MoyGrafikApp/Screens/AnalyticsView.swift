import SwiftUI

struct AnalyticsView: View {
    @Environment(ScheduleStore.self) private var store
    @Binding var showExportView: Bool
    @State private var selectedPeriod: AnalyticsPeriod = .month

    private var displayedHours: Int {
        switch selectedPeriod {
        case .week: return store.weeklyHours.last ?? 16
        case .month: return store.decemberTotalHours
        case .year: return store.decemberTotalHours + 1840
        }
    }

    private var displayedAverage: String {
        switch selectedPeriod {
        case .week:
            return String(format: "%.1f ч", store.averageShiftHours)
        case .month:
            return String(format: "%.1f ч", store.averageShiftHours)
        case .year:
            return "8.0 ч"
        }
    }

    private var chartValues: [(label: String, hours: Int)] {
        switch selectedPeriod {
        case .week:
            return [("Пн", 8), ("Вт", 8), ("Ср", 8), ("Чт", 0)]
        case .month:
            let w = store.weeklyHours
            return [
                ("Нед 1", w[0]),
                ("Нед 2", w[1]),
                ("Нед 3", w[2]),
                ("Нед 4", w[3])
            ]
        case .year:
            return [("Сен", 168), ("Окт", 176), ("Ноя", 160), ("Дек", store.decemberTotalHours)]
        }
    }

    private var chartSubtitle: String {
        switch selectedPeriod {
        case .week: return "По дням"
        case .month: return "По неделям"
        case .year: return "По месяцам"
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.md) {
                // Header
                HStack(alignment: .center, spacing: AppSpacing.md) {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("ДЕКАБРЬ 2026")
                            .font(AppTypography.labelSm)
                            .appTracking(0.6)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                        Text("Аналитика")
                            .font(AppTypography.headlineLg)
                            .appTracking(-0.4)
                            .foregroundStyle(AppColors.onSurface)
                    }
                    Spacer()
                    Button {
                        showExportView = true
                    } label: {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Экспорт")
                                .font(AppTypography.labelMd)
                        }
                        .foregroundStyle(AppColors.onSurface)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(Capsule().fill(Color.white.opacity(0.68)))
                        )
                        .overlay(Capsule().stroke(Color.white, lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }

                // Segmented Control: Неделя | Месяц | Год
                HStack(spacing: AppSpacing.xs) {
                    ForEach(AnalyticsPeriod.allCases) { period in
                        let isActive = selectedPeriod == period
                        Button {
                            withAnimation(.easeOut(duration: 0.18)) {
                                selectedPeriod = period
                            }
                        } label: {
                            Text(period.rawValue)
                                .font(AppTypography.labelMd)
                                .foregroundStyle(isActive ? AppColors.onBlueSurface : AppColors.onSurfaceVariant)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, AppSpacing.sm)
                                .background(
                                    Capsule()
                                        .fill(isActive ? AppColors.blueSurface : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(AppSpacing.xs)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(Color.white.opacity(0.62)))
                )
                .overlay(Capsule().stroke(Color.white, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)

                // 2-Column KPI Row
                HStack(spacing: AppSpacing.sm) {
                    KpiBentoCard(
                        dotColor: AppColors.workDot,
                        title: "ОТРАБОТАНО",
                        value: "\(displayedHours) ч"
                    )
                    KpiBentoCard(
                        dotColor: AppColors.brandBlue,
                        title: "СРЕДНЯЯ СМЕНА",
                        value: displayedAverage
                    )
                }

                // Hours Dynamics Chart Card
                VStack(spacing: AppSpacing.sm) {
                    HStack {
                        Text("Динамика часов")
                            .font(AppTypography.titleMd)
                            .appTracking(-0.1)
                            .foregroundStyle(AppColors.onSurface)
                        Spacer()
                        Text(chartSubtitle)
                            .font(AppTypography.labelMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                    }

                    HoursDynamicsChartView(points: chartValues)
                        .frame(height: 196)
                }
                .padding(AppSpacing.lg)
                .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)

                // Month Balance Card
                VStack(spacing: AppSpacing.md) {
                    HStack {
                        Text("Баланс месяца")
                            .font(AppTypography.titleMd)
                            .appTracking(-0.1)
                            .foregroundStyle(AppColors.onSurface)
                        Spacer()
                        Text("\(store.workPercentage)% / \(store.offPercentage)%")
                            .font(AppTypography.labelMd)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.onSurfaceVariant)
                    }

                    GeometryReader { geo in
                        let totalWidth = max(1, geo.size.width - AppSpacing.xs)
                        let workRatio = CGFloat(store.workPercentage) / 100.0
                        HStack(spacing: AppSpacing.xs) {
                            Capsule()
                                .fill(AppColors.workDot)
                                .frame(width: max(8, totalWidth * workRatio))
                            Capsule()
                                .fill(AppColors.offDot)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 12)

                    HStack {
                        HStack(spacing: AppSpacing.xs) {
                            Circle()
                                .fill(AppColors.workDot)
                                .frame(width: 10, height: 10)
                            Text("\(store.decemberWorkDaysCount) рабочих дней")
                                .font(AppTypography.labelMd)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.onSurface)
                        }
                        Spacer()
                        HStack(spacing: AppSpacing.xs) {
                            Circle()
                                .fill(AppColors.offDot)
                                .frame(width: 10, height: 10)
                            Text("\(store.decemberOffDaysCount) выходных дней")
                                .font(AppTypography.labelMd)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.onSurface)
                        }
                    }
                }
                .padding(AppSpacing.lg)
                .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.80)

                // Recommendation Insight Card
                if store.settings.aiInsightsEnabled {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("+ РЕКОМЕНДАЦИЯ")
                            .font(AppTypography.labelXs)
                            .appTracking(0.6)
                            .foregroundStyle(AppColors.brandBlue)
                        Text("Темп на 12% выше ноября. Запланируйте выходной в субботу, 26 декабря.")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurface)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(AppSpacing.lg)
                    .frostedCard(cornerRadius: AppRadius.lg, opacity: 0.85)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, 92)
        }
    }
}

private struct HoursDynamicsChartView: View {
    let points: [(label: String, hours: Int)]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let leftPad: CGFloat = 36
            let rightPad: CGFloat = 22
            let topPad: CGFloat = 34
            let bottomPad: CGFloat = 30
            let plotW = max(1, w - leftPad - rightPad)
            let baselineY = geo.size.height - bottomPad
            let plotH = max(1, baselineY - topPad)

            let maxHours = max(40, points.map(\.hours).max() ?? 40)
            let midHours = maxHours / 2

            let xs: [CGFloat] = points.indices.map { idx in
                guard points.count > 1 else { return leftPad + plotW / 2 }
                return leftPad + 18 + (plotW - 36) * CGFloat(idx) / CGFloat(points.count - 1)
            }
            let ys: [CGFloat] = points.map { pt in
                let ratio = CGFloat(pt.hours) / CGFloat(maxHours)
                return baselineY - ratio * plotH
            }

            ZStack {
                // Horizontal Gridlines & Y-Axis Labels
                Canvas { context, size in
                    let lines: [(y: CGFloat, label: String, dashed: Bool)] = [
                        (topPad, "\(maxHours) ч", true),
                        (topPad + plotH * 0.5, "\(midHours) ч", true),
                        (baselineY, "0 ч", false)
                    ]

                    for item in lines {
                        var path = Path()
                        path.move(to: CGPoint(x: leftPad, y: item.y))
                        path.addLine(to: CGPoint(x: size.width - 8, y: item.y))
                        if item.dashed {
                            context.stroke(path, with: .color(AppColors.outlineVariant), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        } else {
                            context.stroke(path, with: .color(AppColors.outlineVariant), lineWidth: 1)
                        }

                        let text = Text(item.label)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppColors.chartAxis)
                        context.draw(text, at: CGPoint(x: leftPad - 6, y: item.y), anchor: .trailing)
                    }

                    // Smooth Cubic Bezier Curve & Gradient Fill
                    if xs.count >= 2 {
                        var linePath = Path()
                        linePath.move(to: CGPoint(x: xs[0], y: ys[0]))
                        for i in 1..<xs.count {
                            let prev = CGPoint(x: xs[i - 1], y: ys[i - 1])
                            let curr = CGPoint(x: xs[i], y: ys[i])
                            let midX = (prev.x + curr.x) / 2
                            linePath.addCurve(
                                to: curr,
                                control1: CGPoint(x: midX, y: prev.y),
                                control2: CGPoint(x: midX, y: curr.y)
                            )
                        }

                        var areaPath = linePath
                        areaPath.addLine(to: CGPoint(x: xs.last!, y: baselineY))
                        areaPath.addLine(to: CGPoint(x: xs.first!, y: baselineY))
                        areaPath.closeSubpath()

                        let gradient = Gradient(stops: [
                            .init(color: AppColors.brandBlue.opacity(0.30), location: 0.0),
                            .init(color: AppColors.brandBlue.opacity(0.10), location: 0.65),
                            .init(color: AppColors.brandBlue.opacity(0.01), location: 1.0)
                        ])
                        context.fill(
                            areaPath,
                            with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: topPad), endPoint: CGPoint(x: 0, y: baselineY))
                        )

                        context.stroke(
                            linePath,
                            with: .color(AppColors.brandBlue),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                        )
                    }
                }

                // Data Points, Pill Badges & X-Axis Labels
                ForEach(Array(points.enumerated()), id: \.offset) { idx, pt in
                    let x = xs[idx]
                    let y = ys[idx]

                    // Circle Dot
                    Circle()
                        .fill(Color.white)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(AppColors.brandBlue, lineWidth: 2.5))
                        .position(x: x, y: y)

                    // Pill Badge above dot
                    Text("\(pt.hours) ч")
                        .font(AppTypography.chartBadge)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.onBlueSurface)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(AppColors.blueSurface)
                                .overlay(Capsule().stroke(AppColors.blueBorder, lineWidth: 1))
                        )
                        .position(x: x, y: max(12, y - 20))

                    // X-axis label
                    Text(pt.label)
                        .font(AppTypography.labelMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .position(x: x, y: baselineY + 18)
                }
            }
        }
    }
}
