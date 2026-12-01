import SwiftUI

/// A month calendar of brushing: a sun for each morning brush, a moon for each night brush.
struct BrushCalendarSheet: View {
    let history: BrushHistory
    @Environment(\.dismiss) private var dismiss
    @State private var month = Date()

    private var cal: Calendar { history.calendar }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text("BRUSHING").font(.pixel(22))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .black))
                        .frame(width: 34, height: 34).pixelPanel()
                }
                .buttonStyle(.plain)
            }

            HStack {
                monthButton("chevron.left", -1)
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year())).font(.pixel(15))
                Spacer()
                monthButton("chevron.right", 1)
            }

            let totals = history.monthTotals(month)
            HStack(spacing: 16) {
                HStack(spacing: 6) { PixelIconView(icon: .sun, size: 16); Text("\(totals.mornings) mornings").font(.pixel(12)) }
                HStack(spacing: 6) { PixelIconView(icon: .moon, size: 16); Text("\(totals.nights) nights").font(.pixel(12)) }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                // By position: S and T appear twice, so the letters can't be their own ids.
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { Text($0.element).font(.pixel(10)).opacity(0.6) }
                ForEach(0..<leadingBlanks, id: \.self) { _ in Color.clear.frame(height: 52) }
                ForEach(daysInMonth, id: \.self) { dayCell($0) }
            }
            Spacer(minLength: 0)
            Text("Morning is before 2 pm. Brush twice a day!").font(.pixel(11)).opacity(0.6)
        }
        .padding(20)
        .foregroundStyle(Color.ink)
        .background(Color.paper.ignoresSafeArea())
        .accessibilityIdentifier("calendar")
    }

    private func monthButton(_ icon: String, _ step: Int) -> some View {
        Button { month = cal.date(byAdding: .month, value: step, to: month) ?? month } label: {
            Image(systemName: icon).font(.system(size: 14, weight: .black)).frame(width: 34, height: 30).pixelPanel()
        }
        .buttonStyle(.plain)
    }

    private var weekdaySymbols: [String] {
        let s = cal.veryShortWeekdaySymbols
        let first = cal.firstWeekday - 1
        return Array(s[first...] + s[..<first])
    }

    private var monthStart: Date { cal.date(from: cal.dateComponents([.year, .month], from: month)) ?? month }

    private var leadingBlanks: Int { (cal.component(.weekday, from: monthStart) - cal.firstWeekday + 7) % 7 }

    private var daysInMonth: [Date] {
        let n = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        return (0..<n).compactMap { cal.date(byAdding: .day, value: $0, to: monthStart) }
    }

    private func dayCell(_ date: Date) -> some View {
        let d = history.day(date)
        let today = cal.isDateInToday(date)
        return VStack(spacing: 3) {
            Text("\(cal.component(.day, from: date))").font(.pixel(10))
            HStack(spacing: 2) {
                PixelIconView(icon: .sun, size: 11).opacity(d.morning ? 1 : 0.15)
                PixelIconView(icon: .moon, size: 11).opacity(d.night ? 1 : 0.15)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 52)
        .background(d.both ? Color(hex: "9AF0B0") : today ? Color(hex: "FFE7A8") : Color.white.opacity(0.7))
        .overlay(Rectangle().stroke(Color.ink, lineWidth: today ? 2.5 : 1))
    }
}
