import SwiftUI

struct SleepView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showLog = false

    private var heat: [Int] {
        store.sleepLog.suffix(14).map(\.score)
    }

    var body: some View {
        ZStack {
            ScreenCanvas(glow: AppColor.sleep)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                    ScreenTitle(
                        title: "Sleep",
                        subtitle: "Goal \(String(format: "%.1f", store.sleepGoalHours)) h · average \(String(format: "%.1f", averageHours)) h"
                    )

                    lastNightCard
                    weekCard
                    consistencyCard
                    stagesCard
                    tipCard

                    PrimaryPillButton(title: "Log last night", systemImage: "moon.zzz.fill") {
                        showLog = true
                    }
            }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $showLog) {
            SleepLogSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
    }

    private var averageHours: Double {
        guard !store.sleepLog.isEmpty else { return 0 }
        return store.sleepLog.reduce(0) { $0 + $1.hours } / Double(store.sleepLog.count)
    }

    private var lastNightCard: some View {
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Last night")
                        .font(.display(16, .semibold))
                    Text(store.lastNight.map { DateText.relative($0.date) } ?? "No data")
                        .font(.display(11, .regular))
                        .foregroundStyle(AppColor.textSecondary)
                }
                Spacer()
                TagLabel(text: "Quality \(store.sleepScore)", tint: AppColor.sleep)
            }

            PhotoHero(imageName: "PhotoSleep", height: 176) {
                HStack(alignment: .bottom, spacing: 14) {
                    VStack(spacing: 0) {
                        Text(String(format: "%.1f", store.sleepHours))
                            .font(.number(34, .bold))
                            .foregroundStyle(Color.white)
                        Text("hours")
                            .font(.display(10, .medium))
                            .foregroundStyle(Color.white.opacity(0.7))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "moon.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text(store.lastNight?.bedtime ?? "--:--")
                        }
                        HStack(spacing: 6) {
                            Image(systemName: "sun.max.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text(store.lastNight?.wake ?? "--:--")
                        }
                    }
                    .font(.number(12, .medium))
                    .foregroundStyle(Color.white.opacity(0.85))

                    Spacer(minLength: 0)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("Deep sleep")
                    .font(.display(TypeScale.small, .regular))
                    .foregroundStyle(AppColor.textSecondary)
                Spacer(minLength: 8)
                Text("\(store.lastNight.map { String(format: "%.1f", $0.deepHours) } ?? "0") h")
                    .font(.number(TypeScale.small, .medium))
                    .foregroundStyle(AppColor.textPrimary)
            }
            .padding(.top, 2)
        }
        .card(elevated: true)
    }

    private var weekCard: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "This week")

            WeekBars(
                values: store.sleepChartValues,
                labels: store.sleepChartLabels,
                tint: AppColor.sleep,
                height: 96
            )

            HStack {
                Text("Goal line \(String(format: "%.1f", store.sleepGoalHours)) h")
                    .font(.display(10, .medium))
                    .foregroundStyle(AppColor.textTertiary)
                Spacer()
                Text("\(closedNights) nights on target")
                    .font(.number(10, .medium))
                    .foregroundStyle(AppColor.sleep)
            }
        }
        .card()
    }

    private var closedNights: Int {
        store.sleepLog.filter { $0.hours >= store.sleepGoalHours - 0.5 }.count
    }

    private var consistencyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Consistency")
            ConsistencyGrid(scores: heat, tint: AppColor.sleep)
            Text("Your last \(heat.count) nights. Darker means a higher sleep score.")
                .font(.display(10, .regular))
                .foregroundStyle(AppColor.textTertiary)
        }
        .card()
    }

    private var stagesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Stages")
            MacroBar(label: "Deep", value: store.lastNight?.deepHours ?? 0, target: max(store.sleepHours * 0.22, 0.1), tint: AppColor.sleep)
            MacroBar(label: "REM", value: store.lastNight?.remHours ?? 0, target: max(store.sleepHours * 0.21, 0.1), tint: AppColor.mind)
            MacroBar(label: "Light", value: max(store.sleepHours - (store.lastNight?.deepHours ?? 0) - (store.lastNight?.remHours ?? 0), 0), target: max(store.sleepHours - 1, 0.1), tint: AppColor.textTertiary)
        }
        .card()
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppColor.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text("Tonight")
                    .font(.display(11, .semibold))
                    .foregroundStyle(AppColor.textSecondary)
                Text(sleepTip)
                    .font(.display(13, .regular))
                    .foregroundStyle(AppColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .card()
    }
}

extension SleepView {
    fileprivate var sleepTip: String {
        guard store.lastNight != nil else { return "Log last night to see your sleep trend." }
        let gap = store.sleepGoalHours - store.sleepHours
        if gap > 0.25 {
            return String(format: "You were %.1f h under your goal last night. Keep the same bedtime tonight.", gap)
        }
        return "You reached your sleep goal last night. Keep the same bedtime tonight."
    }
}

// MARK: - Sleep log

struct SleepLogSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var hours: Double = 7.5
    @State private var bedtime = "23:00"
    @State private var wake = "06:45"

    var body: some View {
        SheetShell(title: "Log last night", subtitle: "Enter the hours you slept and your times.") {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hours slept")
                            .font(.display(11, .medium))
                            .foregroundStyle(AppColor.textSecondary)
                        Text(Format.hours(hours))
                            .font(.number(28, .bold))
                            .foregroundStyle(AppColor.sleep)
                    }
                    Spacer()
                }

                Slider(value: $hours, in: 3...12, step: 0.25)
                    .tint(AppColor.sleep)

                HStack(spacing: 10) {
                    timeField(title: "Bedtime", text: $bedtime)
                    timeField(title: "Wake", text: $wake)
                }
            }
            .card()

            HStack(spacing: 8) {
                MetricTile(icon: "bed.double.fill", title: "In bed", value: String(format: "%.1f", hours), unit: "h")
                MetricTile(icon: "target", title: "Goal", value: String(format: "%.1f", store.sleepGoalHours), unit: "h", tint: AppColor.accent)
            }

            PrimaryPillButton(title: "Save sleep", systemImage: "checkmark") {
                store.logSleep(hours: hours, bedtime: bedtime, wake: wake)
                dismiss()
            }
        }
    }

    private func timeField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.display(10, .semibold))
                .foregroundStyle(AppColor.textTertiary)
                .textCase(.uppercase)
            TextField("23:00", text: text)
                .font(.number(15, .semibold))
                .padding(.horizontal, Layout.sp3)
                .frame(minHeight: 44)
                .glass(.quiet, radius: Layout.radiusXS)
        }
    }
}

#Preview {
    SleepView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
