import UserNotifications

/// Schedules one notification per day at 4:40 PM, each showing that day's progress.
/// Safe to call on every launch: it clears what was scheduled before, and every
/// request has a fixed identifier, so nothing ever piles up.
func scheduleProbationNotifications(start: Date, end: Date) {
    let center = UNUserNotificationCenter.current()
    let calendar = Calendar.current

    // Remove everything this app scheduled before (including the old duplicates).
    center.removeAllPendingNotificationRequests()

    let total = end.timeIntervalSince(start)
    let now = Date()
    var day = calendar.startOfDay(for: now)
    var scheduled = 0

    // iOS keeps at most 64 pending notifications per app, so schedule up to 60
    // days ahead. Opening the app again moves the window forward.
    while day <= end && scheduled < 60 {
        var fire = calendar.dateComponents([.year, .month, .day], from: day)
        fire.hour = 16      // 4 PM (24-hour clock)
        fire.minute = 20

        if let fireDate = calendar.date(from: fire), fireDate > now {
            // Same math as ContentView, computed for that day.
            let today = calendar.startOfDay(for: Date())
            let elapsed = day.timeIntervalSince(start)
            let progress = min(max(elapsed / total, 0), 1)
            let remainingPercent = Int(((1 - progress) * 100).rounded())
            let passedDays = calendar.dateComponents([.day], from: start, to: today).day ?? 0

            var passedDaysText: String {
                let days = passedDays
                let dayWord = days == 1 ? "day" : "days"

                // 30-day months, rounded DOWN to the nearest half: 31 → 1, 45 → 1.5, 60 → 2
                let months = (Double(days) / 30 * 2).rounded(.down) / 2

                // Under a month: just the days
                guard months >= 1 else { return "\(days) \(dayWord) passed" }

                let monthNumber = months.formatted(.number.precision(.fractionLength(0...1)))  // "1" or "1.5"
                let monthWord = months == 1 ? "month" : "months"
                return "\(monthNumber) \(monthWord) passed - \(days) \(dayWord)"
            }

            let content = UNMutableNotificationContent()
            content.title = "Probation Period"
            content.body = "Today's progress: \(remainingPercent)% left · \(passedDaysText)"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: fire, repeats: false)
            let id = "probation-\(fire.year ?? 0)-\(fire.month ?? 0)-\(fire.day ?? 0)"
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

            center.add(request) { error in
                if let error {
                    print("Failed to schedule \(id): \(error)")
                }
            }
            scheduled += 1
        }

        guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
        day = next
    }
    print("Scheduled \(scheduled) probation notifications")
}
