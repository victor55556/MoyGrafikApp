import Foundation
import SwiftUI

@Observable
final class ScheduleStore {
    private static let storageKey = "moygrafik_store_v1"

    var isAuthenticated: Bool = false
    var settings: UserSettings = UserSettings() {
        didSet { save() }
    }
    var days: [ShiftDay] = [] {
        didSet { save() }
    }
    var selectedDayNumber: Int = 23

    init() {
        if !load() {
            resetToDemoData()
        }
    }

    func resetToDemoData() {
        settings = UserSettings()
        selectedDayNumber = 23
        days = Self.buildDemoDays()
        save()
    }

    static func buildDemoDays() -> [ShiftDay] {
        var result: [ShiftDay] = []

        // November 23..30, 2026 (23 Mon - 27 Fri work, 28 Sat - 29 Sun off, 30 Mon work)
        for day in 23...30 {
            let isOff = (day == 28 || day == 29)
            let status: DayStatus = isOff ? .off : .work(hours: 8, startTime: "09:00", endTime: "18:00", lunchHours: 1.0)
            result.append(ShiftDay(
                id: String(format: "2026-11-%02d", day),
                year: 2026,
                month: 11,
                day: day,
                status: status,
                countsInSummary: true
            ))
        }

        // December 1..31, 2026 (Dec 1 is Tuesday)
        // Weekdays (Mon-Fri) 1..22 = work 8h; Weekends (5,6,12,13,19,20) = off
        // Dec 23 = work 8h (selected today, countsInSummary = false initially so summary shows 16 / 6 / 128 matching screenshot; becomes true if edited)
        // Dec 24..31 = future
        let decOffDays: Set<Int> = [5, 6, 12, 13, 19, 20]
        for day in 1...31 {
            let status: DayStatus
            let counts: Bool
            if day <= 22 {
                status = decOffDays.contains(day) ? .off : .work(hours: 8, startTime: "09:00", endTime: "18:00", lunchHours: 1.0)
                counts = true
            } else if day == 23 {
                status = .work(hours: 8, startTime: "09:00", endTime: "18:00", lunchHours: 1.0)
                counts = false
            } else {
                status = .future
                counts = false
            }
            result.append(ShiftDay(
                id: String(format: "2026-12-%02d", day),
                year: 2026,
                month: 12,
                day: day,
                status: status,
                countsInSummary: counts
            ))
        }

        return result
    }

    // MARK: - December 2026 Metrics

    var decemberDays: [ShiftDay] {
        days.filter { $0.year == 2026 && $0.month == 12 }.sorted { $0.day < $1.day }
    }

    var decemberWorkDaysCount: Int {
        decemberDays.filter { $0.countsInSummary && $0.status.isWork }.count
    }

    var decemberOffDaysCount: Int {
        decemberDays.filter { $0.countsInSummary && $0.status.isOff }.count
    }

    var decemberTotalHours: Int {
        Int(decemberDays.filter { $0.countsInSummary }.reduce(0.0) { $0 + $1.status.hours })
    }

    var averageShiftHours: Double {
        let count = decemberWorkDaysCount
        guard count > 0 else { return 0 }
        return Double(decemberTotalHours) / Double(count)
    }

    var workPercentage: Int {
        let total = decemberWorkDaysCount + decemberOffDaysCount
        guard total > 0 else { return 0 }
        return Int((Double(decemberWorkDaysCount) / Double(total) * 100.0).rounded())
    }

    var offPercentage: Int {
        100 - workPercentage
    }

    var currentWorkStreak: Int {
        // Longest or current consecutive work streak in December (matches "Серия: 5 рабочих дн.")
        var best = 0
        var current = 0
        for d in decemberDays where d.countsInSummary {
            if d.status.isWork {
                current += 1
                best = max(best, current)
            } else if d.status.isOff {
                current = 0
            }
        }
        return best
    }

    var weeklyHours: [Int] {
        let w1 = decemberDays.filter { (1...6).contains($0.day) && $0.countsInSummary }.reduce(0.0) { $0 + $1.status.hours }
        let w2 = decemberDays.filter { (7...13).contains($0.day) && $0.countsInSummary }.reduce(0.0) { $0 + $1.status.hours }
        let w3 = decemberDays.filter { (14...20).contains($0.day) && $0.countsInSummary }.reduce(0.0) { $0 + $1.status.hours }
        let w4 = decemberDays.filter { (21...31).contains($0.day) && $0.countsInSummary }.reduce(0.0) { $0 + $1.status.hours }
        return [Int(w1), Int(w2), Int(w3), Int(w4)]
    }

    // MARK: - Export Period Metrics (Nov 23 – Dec 22)

    var exportPeriodDays: [ShiftDay] {
        let nov = days.filter { $0.year == 2026 && $0.month == 11 && $0.day >= settings.periodStartDay }.sorted { $0.day < $1.day }
        let dec = days.filter { $0.year == 2026 && $0.month == 12 && $0.day <= settings.periodEndDay }.sorted { $0.day < $1.day }
        return nov + dec
    }

    var exportTotalHours: Int {
        Int(exportPeriodDays.reduce(0.0) { $0 + $1.status.hours })
    }

    var exportWorkDaysCount: Int {
        exportPeriodDays.filter { $0.status.isWork }.count
    }

    var exportOffDaysCount: Int {
        exportPeriodDays.filter { $0.status.isOff }.count
    }

    var exportAverageHours: Double {
        guard exportWorkDaysCount > 0 else { return 0 }
        return Double(exportTotalHours) / Double(exportWorkDaysCount)
    }

    var exportNovWorkDays: Int {
        days.filter { $0.year == 2026 && $0.month == 11 && $0.day >= settings.periodStartDay && $0.status.isWork }.count
    }

    var exportNovHours: Int {
        Int(days.filter { $0.year == 2026 && $0.month == 11 && $0.day >= settings.periodStartDay }.reduce(0.0) { $0 + $1.status.hours })
    }

    var exportDecWorkDays: Int {
        days.filter { $0.year == 2026 && $0.month == 12 && $0.day <= settings.periodEndDay && $0.status.isWork }.count
    }

    var exportDecHours: Int {
        Int(days.filter { $0.year == 2026 && $0.month == 12 && $0.day <= settings.periodEndDay }.reduce(0.0) { $0 + $1.status.hours })
    }

    // MARK: - Actions

    func day(month: Int = 12, dayNumber: Int) -> ShiftDay? {
        days.first { $0.year == 2026 && $0.month == month && $0.day == dayNumber }
    }

    func updateDay(month: Int = 12, dayNumber: Int, status: DayStatus) {
        if let idx = days.firstIndex(where: { $0.year == 2026 && $0.month == month && $0.day == dayNumber }) {
            days[idx].status = status
            days[idx].countsInSummary = true
        }
    }

    func russianWeekdayAndDate(dayNumber: Int) -> String {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = dayNumber
        let calendar = Calendar(identifier: .gregorian)
        guard let date = calendar.date(from: components) else {
            return "\(dayNumber) декабря"
        }
        let weekday = calendar.component(.weekday, from: date)
        let weekdayName: String
        switch weekday {
        case 1: weekdayName = "Воскресенье"
        case 2: weekdayName = "Понедельник"
        case 3: weekdayName = "Вторник"
        case 4: weekdayName = "Среда"
        case 5: weekdayName = "Четверг"
        case 6: weekdayName = "Пятница"
        case 7: weekdayName = "Суббота"
        default: weekdayName = ""
        }
        return "\(weekdayName), \(dayNumber) декабря"
    }

    // MARK: - Persistence

    private struct SavedPayload: Codable {
        let settings: UserSettings
        let days: [ShiftDay]
    }

    private func save() {
        let payload = SavedPayload(settings: settings, days: days)
        if let data = try? JSONEncoder().encode(payload) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func load() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let payload = try? JSONDecoder().decode(SavedPayload.self, from: data),
              !payload.days.isEmpty else {
            return false
        }
        self.settings = payload.settings
        self.days = payload.days
        return true
    }
}
