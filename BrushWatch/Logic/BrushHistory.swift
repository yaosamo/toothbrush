import Foundation

/// Which halves of a day had a brushing: morning is before 2 pm, anything after counts as night.
struct BrushDay: Equatable {
    var morning = false
    var night = false
    var both: Bool { morning && night }
}

/// Reads the brushing log by calendar day.
struct BrushHistory {
    static let morningEndsAtHour = 14

    let log: [Date]
    var calendar = Calendar.current

    /// Morning/night for every day that has brushings, keyed by the start of that day.
    var days: [Date: BrushDay] {
        var out: [Date: BrushDay] = [:]
        for d in log {
            let day = calendar.startOfDay(for: d)
            if calendar.component(.hour, from: d) < Self.morningEndsAtHour { out[day, default: BrushDay()].morning = true }
            else { out[day, default: BrushDay()].night = true }
        }
        return out
    }

    func day(_ date: Date) -> BrushDay { days[calendar.startOfDay(for: date)] ?? BrushDay() }

    /// Mornings and nights brushed within the month containing `date`.
    func monthTotals(_ date: Date) -> (mornings: Int, nights: Int) {
        let days = days.filter { calendar.isDate($0.key, equalTo: date, toGranularity: .month) }.values
        return (days.filter(\.morning).count, days.filter(\.night).count)
    }
}
