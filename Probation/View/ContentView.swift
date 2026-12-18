
import SwiftUI
import Foundation

struct ContentView: View {
    
    let startDate = Calendar.current.date(
        from: DateComponents(year: 2026, month: 12, day: 6)
    )!
    
    let endDate = Calendar.current.date(
        from: DateComponents(year: 2027, month: 3, day: 6)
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
    
    var body: some View {
        VStack(spacing: 25) {
            
            Text("PROBATION PROGRESS")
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
        .padding(30)
    }
    


}

#Preview {
    ContentView()
}
