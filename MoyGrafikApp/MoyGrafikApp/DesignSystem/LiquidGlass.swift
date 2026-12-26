import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case calendar = 0
    case analytics = 1
    case settings = 2

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .calendar: return "Календарь"
        case .analytics: return "Аналитика"
        case .settings: return "Настройки"
        }
    }

    var iconName: String {
        switch self {
        case .calendar: return "calendar"
        case .analytics: return "chart.bar.fill"
        case .settings: return "gearshape"
        }
    }

    var activeIconName: String {
        switch self {
        case .calendar: return "calendar"
        case .analytics: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct LiquidGlassTabBar: View {
    @Binding var selectedTab: AppTab
    @State private var isDraggingLens = false
    @State private var dragProgress: CGFloat? = nil

    private var activeProgress: CGFloat {
        if let dragProgress {
            return dragProgress
        }
        switch selectedTab {
        case .calendar: return 0.0
        case .analytics: return 0.5
        case .settings: return 1.0
        }
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let lensWidth = width * 0.34
            let minX = lensWidth * 0.5 + 4
            let maxX = width - lensWidth * 0.5 - 4
            let currentCenterX = minX + (maxX - minX) * activeProgress

            ZStack {
                // Outer Liquid Glass Dock Capsule
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .fill(Color.white.opacity(0.46))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.82), lineWidth: 1)
                    )
                    .shadow(color: Color(red: 15/255, green: 23/255, blue: 42/255, opacity: 0.12), radius: 18, x: 0, y: 8)

                // Active Pill / Lens Behind or Over Tabs
                LiquidGlassLensPill(isDragging: isDraggingLens)
                    .frame(width: lensWidth, height: geo.size.height - 6)
                    .position(x: currentCenterX, y: geo.size.height / 2)

                // 3 Fixed Tab Items
                HStack(spacing: 4) {
                    ForEach(AppTab.allCases) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: isSelected ? tab.activeIconName : tab.iconName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .symbolRenderingMode(.monochrome)
                                Text(tab.title)
                                    .font(AppTypography.labelXs)
                                    .appTracking(0.3)
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSelected ? AppColors.onBlueSurface : AppColors.tabLensInactive)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        isDraggingLens = true
                        let clampedX = min(max(value.location.x, minX), maxX)
                        let progress = (clampedX - minX) / max(1, (maxX - minX))
                        dragProgress = progress

                        let nearest: AppTab
                        if progress < 0.25 {
                            nearest = .calendar
                        } else if progress < 0.75 {
                            nearest = .analytics
                        } else {
                            nearest = .settings
                        }
                        if nearest != selectedTab {
                            selectedTab = nearest
                        }
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                            dragProgress = nil
                            isDraggingLens = false
                        }
                    }
            )
        }
        .frame(height: 60)
    }
}

private struct LiquidGlassLensPill: View {
    let isDragging: Bool

    var body: some View {
        ZStack {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isDragging ? 0.50 : 0.86),
                                    Color.white.opacity(isDragging ? 0.18 : 0.65)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                // Chromatic / prismatic rim sheen
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.98),
                                    Color(hex: 0x93C5FD).opacity(isDragging ? 0.55 : 0.25),
                                    Color.white.opacity(0.95)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isDragging ? 1.5 : 1.0
                        )
                )
                .shadow(
                    color: AppColors.brandBlue.opacity(isDragging ? 0.24 : 0.12),
                    radius: isDragging ? 18 : 8,
                    x: 0,
                    y: isDragging ? 8 : 2
                )
        }
        .scaleEffect(isDragging ? 1.08 : 1.0)
        .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isDragging)
    }
}
