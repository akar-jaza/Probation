
import SwiftUI
import Foundation

struct ContentView: View {
    
    let startDate = Calendar.current.date(
        from: DateComponents(year: 2026, month: 12, day: 6, hour: 08, minute: 30)
    )!
    
    let endDate = Calendar.current.date(
        from: DateComponents(year: 2027, month: 3, day: 6, hour: 16, minute: 30)
    )!
    
    
    var progress: Double {
        let today = Calendar.current.startOfDay(for: Date())
        let elapsed = today.timeIntervalSince(startDate) // elapsed = today - start = 30
        let total = endDate.timeIntervalSince(startDate) // total   = end - start   = 90
        // progress = 30 / 90 = 0.33  →  33%

        return min(max(elapsed / total, 0), 1)
    }
    
    var remaining: Double {
        1 - progress
    }

    var passedDays: Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: startDate)
        let today = calendar.startOfDay(for: Date())
        let days = calendar.dateComponents([.day], from: start, to: today).day ?? 0
        return max(days, 0)   // 0 before the probation starts
    }

    var passedDaysText: String {
        let days = passedDays
        let dayWord = days == 1 ? "day" : "days"

        // 30-day months, rounded DOWN to the nearest half: 31 → 1, 45 → 1.5, 60 → 2
        let months = (Double(days) / 30 * 2).rounded(.down) / 2

        // Under a month: just the days
        guard months >= 1 else { return "\(days) \(dayWord)" }

        let monthNumber = months.formatted(.number.precision(.fractionLength(0...1)))  // "1" or "1.5"
        let monthWord = months == 1 ? "month" : "months"
        return "\(monthNumber) \(monthWord) - \(days) \(dayWord)"
    }

    var remainingDays: Int? {
        let today = Calendar.current.startOfDay(for: Date())
        return Calendar.current.dateComponents([.day], from: today, to: endDate).day
    }
    
    var body: some View {
        VStack(spacing: 0) {

            VStack(spacing: 25) {
                Text("PROBATION LEFT")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Text(remaining, format: .percent.precision(
                    .fractionLength(0)
                ))
                .font(.system(size: 75, weight: .bold))
                .foregroundStyle(.primary)

                ProgressView(value: remaining)
                    .tint(.primary)
                    .scaleEffect(y: 3)  
            }
            .padding(.bottom, 40)

            VStack (spacing: 12) {
                HStack (spacing: 0) {
                    Text("DAYS PASSED: ")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text("\(passedDaysText)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                }

                Capsule()
                    .fill(.ultraThinMaterial)
                    .frame(width: 55, height: 5)

                HStack (spacing: 0) {
                    Text("DAYS REMAINING: ")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Text("\(remainingDays ?? 0)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
            }

        }
        .padding(30)
        .onAppear {
            askPermission()
        }
        
    }

    func askPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound]
        ) { granted, _ in
            if granted {
                scheduleProbationNotifications(start: startDate, end: endDate)
            }
        }
    }


}

#Preview {
    ContentView()
}
