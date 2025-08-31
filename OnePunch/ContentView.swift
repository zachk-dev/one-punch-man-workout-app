import SwiftUI
import Foundation

struct ContentView: View {
    // Fixed daily targets
    private let targetPushUps = 100
    private let targetSitUps  = 100
    private let targetSquats  = 100
    private let targetRunKm   = 10.0

    // Persist today’s progress
    @AppStorage("op_todayDate") private var storedDate: String = ""
    @AppStorage("op_pushUps")   private var pushUps: Int = 0
    @AppStorage("op_sitUps")    private var sitUps: Int = 0
    @AppStorage("op_squats")    private var squats: Int = 0
    @AppStorage("op_runKm")     private var runKm: Double = 0

    @Environment(\.scenePhase) private var scenePhase

    private var allDone: Bool {
        pushUps >= targetPushUps &&
        sitUps  >= targetSitUps  &&
        squats  >= targetSquats  &&
        runKm   >= targetRunKm
    }

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Today’s One Punch")) {
                    CounterRow(
                        title: "Push-ups",
                        value: Binding(
                            get: { pushUps },
                            set: { pushUps = max(0, min(10_000, $0)) }
                        ),
                        step: 5,
                        target: targetPushUps
                    )
                    CounterRow(
                        title: "Sit-ups",
                        value: Binding(
                            get: { sitUps },
                            set: { sitUps = max(0, min(10_000, $0)) }
                        ),
                        step: 5,
                        target: targetSitUps
                    )
                    CounterRow(
                        title: "Squats",
                        value: Binding(
                            get: { squats },
                            set: { squats = max(0, min(10_000, $0)) }
                        ),
                        step: 5,
                        target: targetSquats
                    )
                    DistanceRow(
                        title: "Run (km)",
                        value: Binding(
                            get: { runKm },
                            set: { runKm = max(0, min(200, $0)) }
                        ),
                        step: 0.5,
                        target: targetRunKm
                    )
                }

                Section {
                    HStack(spacing: 8) {
                        Image(systemName: allDone ? "checkmark.seal.fill" : "bolt.heart")
                        Text(allDone ? "All done!" : "Keep going")
                        Spacer()
                        Text(summaryText)
                            .monospacedDigit()
                            .foregroundColor(.secondary)
                    }
                    .foregroundColor(allDone ? .green : .primary)
                }

                Section {
                    Button(action: {
                        resetToday()
                    }) {
                        Text("Reset Today")
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationBarTitle("One Punch")
            .onAppear(perform: ensureToday)
            .onChange(of: scenePhase) { phase in
                if phase == .active { ensureToday() }
            }
        }
    }

    // MARK: - Helpers

    private var summaryText: String {
        let p = min(pushUps, targetPushUps)
        let s = min(sitUps,  targetSitUps)
        let q = min(squats,  targetSquats)
        let r = min(runKm,   targetRunKm)
        return "\(p)/\(targetPushUps) • \(s)/\(targetSitUps) • \(q)/\(targetSquats) • \(String(format: "%.1f", r))/\(String(format: "%.1f", targetRunKm))km"
    }

    private func ensureToday() {
        let today = Self.dateString(Date())
        if storedDate != today {
            storedDate = today
            resetToday()
        }
    }

    private func resetToday() {
        pushUps = 0
        sitUps  = 0
        squats  = 0
        runKm   = 0
    }

    private static func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

// MARK: - Simple UI Rows

private struct CounterRow: View {
    let title: String
    @Binding var value: Int
    let step: Int
    let target: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text("\(value)/\(target)")
                    .monospacedDigit()
                    .foregroundColor(value >= target ? .green : .secondary)
            }
            HStack(spacing: 12) {
                Button(action: { value = max(0, value - step) }) {
                    Image(systemName: "minus.circle.fill").font(.title2)
                }
                Slider(
                    value: Binding(
                        get: { Double(value) },
                        set: { value = Int($0.rounded()) }
                    ),
                    in: 0...Double(target * 2),
                    step: Double(step)
                )
                Button(action: { value += step }) {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct DistanceRow: View {
    let title: String
    @Binding var value: Double
    let step: Double
    let target: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text("\(String(format: "%.1f", value))/\(String(format: "%.1f", target))")
                    .monospacedDigit()
                    .foregroundColor(value >= target ? .green : .secondary)
            }
            HStack(spacing: 12) {
                Button(action: { value = max(0, value - step) }) {
                    Image(systemName: "minus.circle.fill").font(.title2)
                }
                Slider(value: $value, in: 0...(target * 2), step: step)
                Button(action: { value += step }) {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
