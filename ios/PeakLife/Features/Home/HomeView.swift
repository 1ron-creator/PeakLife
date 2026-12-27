import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var sheet: HomeSheet?

    private enum HomeSheet: String, Identifiable {
        case profile, appearance, habits, workout, meal, sleep

        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            ScreenCanvas()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Layout.sectionSpacing) {
                    header
                    focusHero
                    scoreCard
                    waterCard
                    habitsCard
                    weekCard
                    noteCard
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .sheet(item: $sheet) { item in
            switch item {
            case .profile:
                ProfileView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            case .appearance:
                AppearanceView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            case .habits:
                HabitsView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            case .workout:
                WorkoutLogSheet()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            case .meal:
                MealLogSheet()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            case .sleep:
                SleepLogSheet()
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(Layout.radiusXL)
                    .presentationBackground(AppColor.sheet)
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(DateText.long(Date()).uppercased())
                    .font(.display(11, .medium))
                    .tracking(0.7)
                    .foregroundStyle(AppColor.textTertiary)
                Text(greeting)
                    .font(.display(34, .semibold))
                    .tracking(-1.0)
                    .foregroundStyle(AppColor.textPrimary)
            }

            Spacer(minLength: 8)

            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColor.accent)
                Text("\(store.streak)")
                    .font(.number(13, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
            }
            .padding(.horizontal, Layout.sp3)
            .padding(.vertical, 7)
            .glassCapsule(.quiet)

            Button {
                sheet = .profile
            } label: {
                ZStack {
                    Circle()
                        .fill(AppColor.canvasLift)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().strokeBorder(AppColor.stroke, lineWidth: 1))
                    Text("A")
                        .font(.display(14, .semibold))
                        .foregroundStyle(AppColor.textPrimary)
                }
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("Open profile")
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<18: return "Good afternoon"
        default: return "Good evening"
        }
    }

    // MARK: Daily score

    private var scoreCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Eyebrow(text: "Today")
                Spacer()
                Text(store.score.label)
                    .font(.display(TypeScale.small, .regular))
                    .foregroundStyle(AppColor.textSecondary)
            }

            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Text("\(store.score.total)")
                    .font(.number(62, .medium))
                    .tracking(-2)
                    .foregroundStyle(AppColor.textPrimary)
                Text("/ 100")
                    .font(.display(TypeScale.small, .regular))
                    .foregroundStyle(AppColor.textTertiary)

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 3) {
                    Text(store.todayWorkoutMinutes > 0 ? "\(store.todayWorkoutMinutes) min trained" : "No session yet")
                        .font(.display(TypeScale.small, .semibold))
                        .foregroundStyle(AppColor.textPrimary)
                    Text(lastNightSummary)
                        .font(.display(TypeScale.small, .regular))
                        .foregroundStyle(AppColor.textTertiary)
                }
                .multilineTextAlignment(.trailing)
            }

            VStack(spacing: 8) {
                ForEach([[0, 1], [2, 3]], id: \.self) { pair in
                    HStack(spacing: 8) {
                        ForEach(pair, id: \.self) { index in
                            if store.pillars.indices.contains(index) {
                                let pillar = store.pillars[index]
                                MetricTile(
                                    icon: pillar.symbol,
                                    title: pillar.title,
                                    value: compact(pillar).value,
                                    unit: compact(pillar).unit,
                                    tint: AppColor.textPrimary
                                )
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
            }
        }
        .card()
    }

    /// Short numeral for a stat tile, e.g. "52 min" instead of "52 / 45 min".
    private func compact(_ pillar: PillarSummary) -> (value: String, unit: String?) {
        let head = pillar.valueText.components(separatedBy: " / ").first ?? pillar.valueText
        switch pillar.title {
        case "Sleep": return (head, "h")
        case "Food": return (head, "kcal")
        default: return (head, "min")
        }
    }

    private var lastNightSummary: String {
        guard let night = store.lastNight else { return "No sleep logged" }
        return String(format: "%.1f h sleep", night.hours)
    }

    // MARK: Focus hero

    private var focusHero: some View {
        PhotoHero(imageName: "PhotoStreets", height: 264) {
            VStack(alignment: .leading, spacing: 10) {
                TagLabel(text: store.todayWorkoutMinutes > 0 ? "Done today" : "Today's focus")
                Text(store.todayWorkoutMinutes > 0 ? "Session logged" : "Push day")
                    .font(.display(26, .semibold))
                    .foregroundStyle(Color.white)
                Text(store.todayWorkoutMinutes > 0
                     ? "\(store.todayWorkoutMinutes) min of training. Recovery is part of the plan."
                     : "Chest, shoulders and triceps. 45 minutes, 5 exercises.")
                    .font(.display(TypeScale.small, .regular))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    sheet = .workout
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill").font(.system(size: 10, weight: .bold))
                        Text("Log a workout").font(.display(13, .semibold))
                    }
                    .foregroundStyle(AppColor.textPrimary)
                    .padding(.horizontal, 20)
                    .frame(minHeight: 42)
                    .background(Capsule().fill(Color.white))
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    // MARK: Pillars

    private var pillarGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(store.pillars) { pillar in
                PillarCard(pillar: pillar)
            }
        }
    }

    // MARK: Quick actions

    private var quickActions: some View {
        HStack(spacing: 8) {
            quickAction("Meal", "fork.knife", AppColor.diet) { sheet = .meal }
            quickAction("Sleep", "moon.stars.fill", AppColor.sleep) { sheet = .sleep }
            quickAction("Skin", "face.smiling", AppColor.mind) { sheet = .appearance }
            quickAction("Focus", "timer", AppColor.accent) { sheet = .habits }
        }
    }

    private func quickAction(_ title: String, _ symbol: String, _ tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(tint.opacity(0.13)))
                Text(title)
                    .font(.display(11, .medium))
                    .foregroundStyle(AppColor.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 86)
            .glass(.quiet, radius: Layout.radiusSM)
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: Water

    private var waterCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Eyebrow(text: "Water")
                Spacer()
                Text("\(store.water) of \(store.waterGoal) glasses")
                    .font(.display(TypeScale.small, .regular))
                    .foregroundStyle(AppColor.textTertiary)
            }

            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(String(format: "%.2f L", Double(store.water) * 0.25))
                        .font(.number(24, .medium))
                        .foregroundStyle(AppColor.textPrimary)
                    Text("250 ml each glass")
                        .font(.display(TypeScale.small, .regular))
                        .foregroundStyle(AppColor.textSecondary)
                }

                Spacer(minLength: 0)

                Button {
                    withAnimation(Motion.spring) { store.addWater() }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColor.inkOnAccent)
                        .frame(width: Layout.minTap, height: Layout.minTap)
                        .background(Circle().fill(AppColor.accent))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Add a glass of water")
            }
        }
        .card()
    }

    // MARK: Habits

    private var habitsCard: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Habits", trailing: "All habits") {
                sheet = .habits
            }

            ForEach(store.habits.prefix(3)) { habit in
                HStack(spacing: 10) {
                    Image(systemName: habit.symbol)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(AppColor.canvasLift))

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
                    .accessibilityLabel(habit.doneToday ? "Mark \(habit.title) as not done" : "Mark \(habit.title) as done")
                }
            }
        }
        .card()
    }

    // MARK: Week

    private var weekCard: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "This week") {
                sheet = .profile
            }

            WeekBars(
                values: store.weekScores.map(\.value),
                labels: store.weekScores.map(\.label),
                tint: AppColor.accent,
                height: 92
            )

            HStack {
                Text("Average")
                    .font(.display(11, .medium))
                    .foregroundStyle(AppColor.textTertiary)
                Spacer()
                Text("\(averageScore) / 100")
                    .font(.number(12, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
            }
        }
        .card()
    }

    private var averageScore: Int {
        guard !store.weekScores.isEmpty else { return 0 }
        let total = store.weekScores.reduce(0) { $0 + $1.value }
        return Int((total / Double(store.weekScores.count)).rounded())
    }

    // MARK: Note

    private var noteCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "quote.opening")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(AppColor.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's note")
                    .font(.display(11, .semibold))
                    .foregroundStyle(AppColor.textSecondary)
                Text(store.report.focus)
                    .font(.display(13, .regular))
                    .foregroundStyle(AppColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .card()
    }
}

// MARK: - Pillar card

struct PillarCard: View {
    var pillar: PillarSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: pillar.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(pillar.tint)
                Spacer()
                Text("\(Int(pillar.progress * 100))%")
                    .font(.number(10, .medium))
                    .foregroundStyle(AppColor.textTertiary)
            }

            Text(pillar.title)
                .font(.display(13, .semibold))
                .foregroundStyle(AppColor.textPrimary)

            Text(pillar.valueText)
                .font(.number(12, .medium))
                .foregroundStyle(AppColor.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppColor.canvasLift)
                    Capsule()
                        .fill(pillar.tint)
                        .frame(width: max(geo.size.width * CGFloat(min(max(pillar.progress, 0), 1)), 4))
                }
            }
            .frame(height: 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Layout.nestedPadding)
        .glass(.quiet, radius: Layout.radiusSM)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
