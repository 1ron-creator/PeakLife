import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    // MARK: Onboarding

    @Published var hasOnboarded: Bool {
        didSet { UserDefaults.standard.set(hasOnboarded, forKey: "peaklife.onboarded") }
    }
    @Published var goals: [GoalKind] {
        didSet {
            UserDefaults.standard.set(goals.map(\.rawValue), forKey: "peaklife.goals")
        }
    }

    // MARK: Scores

    @Published private(set) var score: DailyScore = DailyScore()
    @Published private(set) var pillars: [PillarSummary] = []
    @Published private(set) var weekScores: [ChartPoint] = []
    @Published var streak: Int = 12

    // MARK: Gym

    @Published private(set) var workouts: [WorkoutLog] = []
    @Published private(set) var exercises: [ExerciseItem] = []
    @Published var exerciseFilter: String = "All"

    // MARK: Sleep

    @Published private(set) var sleepLog: [SleepEntry] = []
    @Published var sleepGoalHours: Double = 8.0

    // MARK: Nutrition

    @Published private(set) var meals: [MealEntry] = []
    @Published var targets: MacroTargets = MockData.targets
    @Published var water: Int = 5
    @Published var waterGoal: Int = 10

    // MARK: Appearance and mind

    @Published private(set) var skinSteps: [SkinStep] = []
    @Published private(set) var postureChecks: [PostureCheck] = []
    @Published private(set) var habits: [Habit] = []
    @Published private(set) var focusSessions: [FocusSession] = []

    // MARK: Progress

    @Published private(set) var measurements: [Measurement] = []
    @Published private(set) var report: WeeklyReport = MockData.report

    // MARK: Settings

    @Published var notificationsOn: Bool = true
    @Published var healthSyncOn: Bool = false
    @Published var privatePhotosOn: Bool = true

    init() {
        hasOnboarded = UserDefaults.standard.bool(forKey: "peaklife.onboarded")
        let saved = UserDefaults.standard.stringArray(forKey: "peaklife.goals") ?? []
        goals = saved.compactMap { GoalKind(rawValue: $0) }

        workouts = MockData.workouts
        exercises = MockData.exercises
        sleepLog = MockData.sleepLog
        meals = MockData.meals
        skinSteps = MockData.skinSteps
        postureChecks = MockData.postureChecks
        habits = MockData.habits
        focusSessions = MockData.focusSessions
        measurements = MockData.measurements

        recompute()
    }

    // MARK: Derived values

    var todayWorkoutMinutes: Int {
        workouts
            .filter { Calendar.current.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.durationMin }
    }

    var lastNight: SleepEntry? { sleepLog.last }

    var sleepHours: Double { lastNight?.hours ?? 0 }

    var sleepScore: Int { lastNight?.score ?? 0 }

    var caloriesEaten: Int { meals.reduce(0) { $0 + $1.calories } }

    var proteinEaten: Double { meals.reduce(0) { $0 + $1.protein } }

    var carbsEaten: Double { meals.reduce(0) { $0 + $1.carbs } }

    var fatEaten: Double { meals.reduce(0) { $0 + $1.fat } }

    var caloriesLeft: Int { max(targets.calories - caloriesEaten, 0) }

    var focusMinutesToday: Int {
        focusSessions
            .filter { Calendar.current.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.minutes }
    }

    var habitsDone: Int { habits.filter(\.doneToday).count }

    var skinDone: Int { skinSteps.filter(\.done).count }

    var postureDone: Int { postureChecks.filter(\.done).count }

    var waterProgress: Double {
        waterGoal > 0 ? min(Double(water) / Double(waterGoal), 1) : 0
    }

    var totalVolume: Double { workouts.reduce(0) { $0 + $1.volume } }

    var exerciseFilters: [String] {
        ["All"] + Array(Set(exercises.map(\.muscle))).sorted()
    }

    var filteredExercises: [ExerciseItem] {
        exerciseFilter == "All" ? exercises : exercises.filter { $0.muscle == exerciseFilter }
    }

    var sleepChartValues: [Double] { sleepLog.map(\.hours) }

    var sleepChartLabels: [String] { sleepLog.map { DateText.weekday($0.date) } }

    // MARK: Score engine

    func recompute() {
        let bodyValue = min(Double(todayWorkoutMinutes) / 45, 1)
        let sleepValue = targetRatio(Double(sleepScore), 100)
        let dietValue = caloriesCloseness()
        let habitRatio = habits.isEmpty ? 0 : Double(habitsDone) / Double(habits.count)
        let mindValue = min(Double(focusMinutesToday) / 60 + habitRatio * 0.4, 1.2)

        score = DailyScore(
            body: Int((bodyValue * 100).rounded()),
            sleep: Int((sleepValue * 100).rounded()),
            diet: Int((dietValue * 100).rounded()),
            mind: Int((min(mindValue, 1) * 100).rounded())
        )

        pillars = [
            PillarSummary(
                id: "body",
                title: "Body",
                valueText: "\(todayWorkoutMinutes) / 45 min",
                progress: bodyValue,
                tint: AppColor.body,
                symbol: "figure.strengthtraining.traditional",
                detail: "Strength and movement"
            ),
            PillarSummary(
                id: "sleep",
                title: "Sleep",
                valueText: String(format: "%.1f / %.0f h", sleepHours, sleepGoalHours),
                progress: targetRatio(sleepHours, sleepGoalHours),
                tint: AppColor.sleep,
                symbol: "moon.stars.fill",
                detail: "Last night \(sleepScore) score"
            ),
            PillarSummary(
                id: "diet",
                title: "Food",
                valueText: "\(caloriesEaten) / \(targets.calories) kcal",
                progress: dietValue,
                tint: AppColor.diet,
                symbol: "fork.knife",
                detail: "\(Int(proteinEaten)) g protein so far"
            ),
            PillarSummary(
                id: "mind",
                title: "Mind",
                valueText: "\(focusMinutesToday) / 60 min focus",
                progress: min(mindValue, 1),
                tint: AppColor.mind,
                symbol: "brain.head.profile",
                detail: "\(habitsDone) of \(habits.count) habits done"
            )
        ]

        weekScores = MockData.weekScores(today: score.total)
    }

    private func caloriesCloseness() -> Double {
        guard targets.calories > 0 else { return 0 }
        let eaten = Double(caloriesEaten + 600)
        let target = Double(targets.calories)
        let diff = abs(eaten - target) / target
        return max(0, min(1, 1 - diff))
    }

    private func targetRatio(_ value: Double, _ goal: Double) -> Double {
        guard goal > 0 else { return 0 }
        return min(max(value / goal, 0), 1)
    }

    // MARK: Logging

    func logWorkout(title: String, focus: String, durationMin: Int, calories: Int, exercises logged: [ExerciseLog]) {
        let workout = WorkoutLog(
            title: title.isEmpty ? "Training session" : title,
            focus: focus.isEmpty ? "Full body" : focus,
            date: Date(),
            durationMin: durationMin,
            calories: calories,
            exercises: logged
        )
        workouts.insert(workout, at: 0)
        recompute()
        Haptics.success()
    }

    func logMeal(name: String, slot: MealSlot, calories: Int, protein: Double, carbs: Double, fat: Double) {
        let meal = MealEntry(
            name: name.isEmpty ? "Quick meal" : name,
            slot: slot,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat
        )
        meals.append(meal)
        recompute()
        Haptics.impact(.light)
    }

    func logSleep(hours: Double, bedtime: String, wake: String) {
        let computed = min(100, Int((hours / sleepGoalHours) * 82 + 12))
        let entry = SleepEntry(
            date: Date(),
            hours: hours,
            deepHours: hours * 0.22,
            remHours: hours * 0.21,
            score: max(30, min(100, computed)),
            bedtime: bedtime,
            wake: wake
        )
        if Calendar.current.isDateInToday(sleepLog.last?.date ?? Date.distantPast) {
            sleepLog[sleepLog.count - 1] = entry
        } else {
            sleepLog.append(entry)
        }
        recompute()
        Haptics.success()
    }

    func addWater() {
        guard water < waterGoal + 4 else { return }
        water += 1
        Haptics.impact(.light)
        recompute()
    }

    func removeWater() {
        guard water > 0 else { return }
        water -= 1
        recompute()
    }

    func toggleHabit(_ id: UUID) {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return }
        habits[index].doneToday.toggle()
        if habits[index].doneToday {
            habits[index].streak += 1
            Haptics.impact(.light)
        }
        recompute()
    }

    func toggleSkinStep(_ id: UUID) {
        guard let index = skinSteps.firstIndex(where: { $0.id == id }) else { return }
        skinSteps[index].done.toggle()
        Haptics.impact(.light)
    }

    func togglePostureCheck(_ id: UUID) {
        guard let index = postureChecks.firstIndex(where: { $0.id == id }) else { return }
        postureChecks[index].done.toggle()
        Haptics.impact(.light)
    }

    func addFocusSession(minutes: Int, label: String) {
        focusSessions.append(FocusSession(label: label, minutes: minutes, date: Date()))
        recompute()
        Haptics.success()
    }

    func addMealPhotoNote() {
        // Private progress photo entry point. No image is stored in this build.
    }

    func updateTargets(calories: Int, protein: Double, carbs: Double, fat: Double) {
        targets = MacroTargets(calories: calories, protein: protein, carbs: carbs, fat: fat)
        recompute()
    }

    func resetOnboarding() {
        hasOnboarded = false
        goals = []
    }
}
