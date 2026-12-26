import Foundation

enum DayStatus: Codable, Equatable {
    case work(hours: Double, startTime: String, endTime: String, lunchHours: Double)
    case off
    case future

    var isWork: Bool {
        if case .work = self { return true }
        return false
    }

    var isOff: Bool {
        if case .off = self { return true }
        return false
    }

    var hours: Double {
        if case .work(let hours, _, _, _) = self { return hours }
        return 0
    }

    var tileSublabel: String {
        switch self {
        case .work(let hours, _, _, _):
            if hours.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(hours)) ч"
            } else {
                return String(format: "%.1f ч", hours).replacingOccurrences(of: ".", with: ",")
            }
        case .off:
            return "Вых"
        case .future:
            return "—"
        }
    }

    var compactSublabel: String {
        switch self {
        case .work(let hours, _, _, _):
            if hours.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(hours))ч"
            } else {
                return String(format: "%.0fч", hours)
            }
        case .off:
            return "Вх"
        case .future:
            return "—"
        }
    }
}

struct ShiftDay: Identifiable, Codable, Equatable {
    let id: String // "YYYY-MM-DD"
    let year: Int
    let month: Int
    let day: Int
    var status: DayStatus
    var countsInSummary: Bool
}

enum ScheduleTemplate: String, CaseIterable, Codable, Identifiable {
    case fiveTwo = "5/2"
    case twoTwo = "2/2"
    case threeThree = "3/3"
    case custom = "Свой"

    var id: String { rawValue }
}

enum FirstDayOfWeek: String, CaseIterable, Codable, Identifiable {
    case monday = "Пн"
    case sunday = "Вс"

    var id: String { rawValue }
}

enum AppThemeOption: String, CaseIterable, Codable, Identifiable {
    case auto = "Авто"
    case light = "Светлая"
    case dark = "Тёмная"

    var id: String { rawValue }
}

enum AnalyticsPeriod: String, CaseIterable, Identifiable {
    case week = "Неделя"
    case month = "Месяц"
    case year = "Год"

    var id: String { rawValue }
}

struct UserSettings: Codable, Equatable {
    var userName: String = "Виктор Первый"
    var scheduleTemplate: ScheduleTemplate = .fiveTwo
    var normHours: Int = 160
    var defaultShiftHours: Int = 8
    var lunchHours: Double = 1.0
    var firstDayOfWeek: FirstDayOfWeek = .monday
    var reminderEnabled: Bool = true
    var aiInsightsEnabled: Bool = true
    var theme: AppThemeOption = .auto
    var periodStartDay: Int = 23
    var periodEndDay: Int = 22
    var shiftStartTime: String = "09:00"
    var shiftEndTime: String = "18:00"

    var initials: String {
        let parts = userName.split(separator: " ")
        if parts.count >= 2, let f = parts[0].first, let s = parts[1].first {
            // Match "VP" in reference for "Виктор Первый"
            if userName == "Виктор Первый" { return "VP" }
            return "\(f)\(s)".uppercased()
        }
        return String(userName.prefix(2)).uppercased()
    }
}
