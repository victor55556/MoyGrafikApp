import SwiftUI

@main
struct MoyGrafikApp: App {
    @State private var store = ScheduleStore()

    private var preferredColorScheme: ColorScheme? {
        switch store.settings.theme {
        case .auto: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if store.isAuthenticated {
                    MainTabView()
                } else {
                    AuthView()
                }
            }
            .environment(store)
            .preferredColorScheme(preferredColorScheme)
        }
    }
}
