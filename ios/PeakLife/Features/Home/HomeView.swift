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
                    scoreCard
                    focusHero
                    pillarGrid
                    quickActions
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
                    .font(.display(32, .bold))
                    .tracking(-0.96)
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
                        .fill(LinearGradient(colors: [AppColor.accent.opacity(0.85), AppColor.accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 38, height: 38)
                        .overlay(Circle().strokeBorder(Glass.rim, lineWidth: 1))
                        .shadow(color: AppColor.accent.opacity(0.30), radius: 14, y: 7)
                    Text("A")
                        .font(.display(16, .bold))
                        .foregroundStyle(Color.black)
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
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily score")
                        .font(.display(16, .semibold))
                    Text(store.score.label)
                        .font(.display(12, .regular))
                        .foregroundStyle(AppColor.textSecondary)
                }
                Spacer()
                TagLabel(text: "Live", tint: AppColor.accent)
            }

            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(progress: Double(store.score.total) / 100, lineWidth: 13, tint: AppColor.accent)
                        .frame(width: 124, height: 124)

                    VStack(spacing: 0) {
                        Text("\(store.score.total)")
                            .font(.number(38, .bold))
                            .foregroundStyle(AppColor.textPrimary)
                        Text("out of 100")
                            .font(.display(9, .medium))
                            .foregroundStyle(AppColor.textTertiary)
                    }
                }

                VStack(spacing: 12) {
                    ForEach(store.pillars) { pillar in
                        LegendRow(
                            color: pillar.tint,
                            title: pillar.title,
                            value: pillar.valueText,
                            progress: pillar.progress
                        )
                    }
                }
            }
        }
        .card(elevated: true)
    }

    // MARK: Focus hero

    private var focusHero: some View {
        PhotoHero(imageName: "PhotoStreets", height: 228, bleed: true) {
            VStack(alignment: .leading, spacing: 10) {
                TagLabel(text: store.todayWorkoutMinutes > 0 ? "Done today" : "Today's focus")
                Text(store.todayWorkoutMinutes > 0 ? "Session logged" : "Push day")
                    .font(.display(24, .bold))
                    .foregroundStyle(Color.white)
                Text(store.todayWorkoutMinutes > 0
                     ? "\(store.todayWorkoutMinutes) min of training. Recovery is part of the plan."
                     : "Chest, shoulders and triceps. 45 minutes, 5 exercises.")
                    .font(.display(12, .regular))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    sheet = .workout
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill").font(.system(size: 10, weight: .bold))
                        Text("Log a workout").font(.display(13, .semibold))
                    }
                    .foregroundStyle(Color.black)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 38)
                    .background(Capsule().fill(AppColor.accent))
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
        HStack(spacing: 14) {
            ZStack {
                ProgressRing(progress: store.waterProgress, lineWidth: 6, tint: AppColor.water)
                    .frame(width: 52, height: 52)
                Image(systemName: "drop.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.water)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Water")
                    .font(.display(14, .semibold))
                Text("\(store.water) of \(store.waterGoal) glasses")
                    .font(.display(11, .regular))
                    .foregroundStyle(AppColor.textSecondary)
            }

            Spacer(minLength: 0)

            Button {
                withAnimation(Motion.spring) { store.addWater() }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.black)
                    .frame(width: Layout.minTap, height: Layout.minTap)
                    .background(Circle().fill(AppColor.water))
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("Add a glass of water")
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
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(habit.tint)
                        .frame(width: 30, height: 30)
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
                    Capsule().fill(Color.white.opacity(0.07))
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
        .preferredColorScheme(.dark)
}
