import SwiftUI
import Combine

struct HabitsView: View {
    @EnvironmentObject private var store: AppStore

    @State private var remaining = 25 * 60
    @State private var isRunning = false
    @State private var focusLabel = "Deep work"
    @State private var sessionsToday = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var timeText: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    private var progress: Double {
        let total = Double(25 * 60)
        return 1 - Double(remaining) / total
    }

    var body: some View {
        SheetShell(title: "Habits & focus", subtitle: "\(store.habitsDone) of \(store.habits.count) habits done today") {
            focusCard
            habitsCard
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            if remaining > 0 {
                remaining -= 1
            } else {
                isRunning = false
                sessionsToday += 1
                store.addFocusSession(minutes: 25, label: focusLabel)
                remaining = 25 * 60
            }
        }
    }

    // MARK: Focus timer

    private var focusCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Focus timer")
                    .font(.display(16, .semibold))
                Spacer()
                TagLabel(text: "\(store.focusMinutesToday) min today", tint: AppColor.mind)
            }

            ZStack {
                ProgressRing(progress: progress, lineWidth: 9, tint: AppColor.accent, animate: false)
                    .frame(width: 132, height: 132)
                VStack(spacing: 2) {
                    Text(timeText)
                        .font(.number(28, .bold))
                        .foregroundStyle(AppColor.textPrimary)
                    Text(isRunning ? "running" : "ready")
                        .font(.display(10, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["Deep work", "Reading", "Stretch"], id: \.self) { label in
                        Chip(title: label, isSelected: focusLabel == label) {
                            focusLabel = label
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()

            HStack(spacing: 10) {
                Button {
                    isRunning.toggle()
                    Haptics.impact(.light)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text(isRunning ? "Pause" : "Start")
                            .font(.display(14, .semibold))
                    }
                    .foregroundStyle(AppColor.inkOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(Capsule().fill(AppColor.accent))
                }
                .buttonStyle(PressableStyle())

                Button {
                    store.addFocusSession(minutes: 25, label: focusLabel)
                    remaining = 25 * 60
                    isRunning = false
                } label: {
                    Text("Log 25 min")
                        .font(.display(14, .semibold))
                        .foregroundStyle(AppColor.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 48)
                        .glassCapsule()
                }
                .buttonStyle(PressableStyle())
            }
        }
        .card(elevated: true)
    }

    // MARK: Habits

    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Daily habits")

            ForEach(store.habits) { habit in
                HStack(spacing: 10) {
                    Image(systemName: habit.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(habit.tint)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(habit.tint.opacity(0.13)))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.title)
                            .font(.display(13, .medium))
                            .foregroundStyle(AppColor.textPrimary)
                        Text("\(habit.streak) day streak · \(habit.targetPerWeek)× a week")
                            .font(.display(10, .regular))
                            .foregroundStyle(AppColor.textTertiary)
                    }

                    Spacer(minLength: 0)

                    Button {
                        withAnimation(Motion.spring) { store.toggleHabit(habit.id) }
                    } label: {
                        CheckCircle(isOn: habit.doneToday, tint: habit.tint)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(habit.title), \(habit.doneToday ? "done" : "not done")")
                }
                .frame(minHeight: 48)
            }
        }
        .card()
    }
}

#Preview {
    HabitsView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
