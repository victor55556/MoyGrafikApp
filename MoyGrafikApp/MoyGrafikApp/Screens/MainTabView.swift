import SwiftUI

struct MainTabView: View {
    @Environment(ScheduleStore.self) private var store

    @State private var selectedTab: AppTab = .calendar
    @State private var editingDayNumber: Int? = nil
    @State private var showProfileSheet = false
    @State private var showPeriodSheet = false
    @State private var showExportView = false

    var body: some View {
        ZStack {
            FrostedBackground()

            // Active Tab Content
            Group {
                switch selectedTab {
                case .calendar:
                    CalendarView(editingDayNumber: $editingDayNumber)
                case .analytics:
                    AnalyticsView(showExportView: $showExportView)
                case .settings:
                    SettingsView(
                        showProfileSheet: $showProfileSheet,
                        showPeriodSheet: $showPeriodSheet,
                        showExportView: $showExportView
                    )
                }
            }

            // Floating iOS 26 Liquid Glass Tab Bar
            VStack {
                Spacer()
                LiquidGlassTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.sm)
            }

            // Shift Edit Bottom Sheet (Variation B1)
            if let dayNumber = editingDayNumber {
                ShiftEditSheet(dayNumber: dayNumber) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        editingDayNumber = nil
                    }
                }
                .zIndex(20)
            }

            // Profile Edit Dialog
            if showProfileSheet {
                ProfileEditSheet {
                    withAnimation(.easeOut(duration: 0.18)) {
                        showProfileSheet = false
                    }
                }
                .zIndex(30)
            }

            // Period Settings Dialog
            if showPeriodSheet {
                PeriodSettingsSheet {
                    withAnimation(.easeOut(duration: 0.18)) {
                        showPeriodSheet = false
                    }
                }
                .zIndex(30)
            }
        }
        .animation(.easeOut(duration: 0.2), value: editingDayNumber != nil)
        .animation(.easeOut(duration: 0.18), value: showProfileSheet)
        .animation(.easeOut(duration: 0.18), value: showPeriodSheet)
        .fullScreenCover(isPresented: $showExportView) {
            ExportPeriodView()
                .environment(store)
        }
    }
}
