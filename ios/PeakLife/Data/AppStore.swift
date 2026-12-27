import SwiftUI

// MARK: - Saved state
// Plain values only, so the whole store can be written to disk between launches.

private struct SavedExercise: Codable {
    var name: String
    var sets: Int
    var reps: Int
    var weightKg: Double
}

private struct SavedWorkout: Codable {
    var title: String
    var focus: String
    var date: Date
    var durationMin: Int
    var calories: Int
    var exercises: [SavedExercise]
}

private struct SavedMeal: Codable {
    var name: String
    var slot: String
    var date: Date
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
}

private struct SavedSleep: Codable {
    var date: Date
    var hours: Double
    var deepHours: Double
    var remHours: Double
    var score: Int
    var bedtime: String
    var wake: String
}

private struct SavedHabit: Codable {
    var title: String
    var streak: Int
    var done: Bool
}

private struct SavedStep: Codable {
    var title: String
    var done: Bool
}

private struct SavedFocus: Codable {
    var label: String
    var minutes: Int
    var date: Date
}

private struct SavedState: Codable {
    var version: Int
    var onboarded: Bool
    var name: String
    var goals: [String]
    var day: String
    var history: [String: Int]
    var sleepGoal: Double
    var water: Int
    var waterGoal: Int
    var weight: Double
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var notifications: Bool
    var healthSync: Bool
    var privatePhotos: Bool
    var meals: [SavedMeal]
    var workouts: [SavedWorkout]
    var sleep: [SavedSleep]
    var habits: [SavedHabit]
    var skin: [SavedStep]
    var posture: [SavedStep]
    var focus: [SavedFocus]
}

@MainActor
final class AppStore: ObservableObject {
    private static let stateKey = "peaklife.state.v1"

    // MARK: Onboarding and identity

    @Published var hasOnboarded: Bool = false
    @Published var name: String = "" { didSet { saveNow() } }
    @Published var goals: [GoalKind] = [] { didSet { saveNow() } }

    // MARK: Scores

    @Published private(set) var score: DailyScore = DailyScore()
    @Published private(set) var pillars: [PillarSummary] = []
    @Published private(set) var weekScores: [ChartPoint] = []
    @Published private(set) var history: [String: Int] = [:]
    @Published private(set) var dayStamp: String = ""

    // MARK: Gym

    @Published private(set) var workouts: [WorkoutLog] = []
    @Published private(set) var exercises: [ExerciseItem] = MockData.exercises
    @Published var exerciseFilter: String = "All"

    // MARK: Sleep

    @Published private(set) var sleepLog: [SleepEntry] = []
    @Published var sleepGoalHours: Double = 8.0 {
        didSet {
            recompute()
            saveNow()
        }
    }

    // MARK: Nutrition

    @Published private(set) var meals: [MealEntry] = []
    @Published var targets: MacroTargets = MockData.targets
    @Published var water: Int = 0
    @Published var waterGoal: Int = 10 { didSet { saveNow() } }
    @Published var weightKg: Double = 78

    // MARK: Appearance and mind

    @Published private(set) var skinSteps: [SkinStep] = []
    @Published private(set) var postureChecks: [PostureCheck] = []
    @Published private(set) var habits: [Habit] = []
    @Published private(set) var focusSessions: [FocusSession] = []

    // MARK: Progress

    @Published private(set) var measurements: [Measurement] = []

    // MARK: Settings

    @Published var notificationsOn: Bool = true { didSet { saveNow() } }
    @Published var healthSyncOn: Bool = false { didSet { saveNow() } }
    @Published var privatePhotosOn: Bool = true { didSet { saveNow() } }

    // MARK: Lifecycle

    init() {
        // UI tests ask for a clean install with -peaklife.reset YES.
        if UserDefaults.standard.bool(forKey: "peaklife.reset") {
            UserDefaults.standard.removeObject(forKey: Self.stateKey)
            UserDefaults.standard.removeObject(forKey: "peaklife.onboarded")
            UserDefaults.standard.removeObject(forKey: "peaklife.goals")
        }

        exercises = MockData.exercises
        targets = MockData.targets

        if let data = UserDefaults.standard.data(forKey: Self.stateKey),
           let saved = try? JSONDecoder().decode(SavedState.self, from: data) {
            apply(saved)
        } else {
            seedDemo()
            dayStamp = Self.dayKey(Date())
            hasOnboarded = UserDefaults.standard.bool(forKey: "peaklife.onboarded")
            let oldGoals = UserDefaults.standard.stringArray(forKey: "peaklife.goals") ?? []
            let migrated = oldGoals.compactMap { GoalKind(rawValue: $0) }
            goals = migrated.isEmpty ? [.body, .sleep, .diet] : migrated
        }

        // A launch argument still opens the tabs for UI tests.
        if UserDefaults.standard.bool(forKey: "peaklife.onboarded") {
            hasOnboarded = true
        }

        refreshDayIfNeeded()
        recompute()
        saveNow()
    }

    // MARK: Derived values

    var todayWorkoutMinutes: Int {
        workouts
            .filter { Calendar.current.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.durationMin }
    }

    var workoutsThisWeek: Int {
        let calendar = Calendar.current
        return workouts.filter {
            calendar.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear)
        }.count
    }

    var lastNight: SleepEntry? { sleepLog.last }

    var sleepHours: Double { lastNight?.hours ?? 0 }

    var sleepScore: Int { lastNight?.score ?? 0 }

    private var mealsToday: [MealEntry] {
        meals.filter { Calendar.current.isDateInToday($0.date) }
    }

    var caloriesEaten: Int { mealsToday.reduce(0) { $0 + $1.calories } }

    var proteinEaten: Double { mealsToday.reduce(0) { $0 + $1.protein } }

    var carbsEaten: Double { mealsToday.reduce(0) { $0 + $1.carbs } }

    var fatEaten: Double { mealsToday.reduce(0) { $0 + $1.fat } }

    var caloriesLeft: Int { max(targets.calories - caloriesEaten, 0) }

    var proteinLeft: Double { max(targets.protein - proteinEaten, 0) }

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

    /// Consecutive days with any logged score, ending today or yesterday.
    var streak: Int {
        let calendar = Calendar.current
        var count = 0
        for offset in 0..<365 {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: Date()) else { break }
            if (history[Self.dayKey(date)] ?? 0) > 0 {
                count += 1
            } else if offset > 0 {
                break
            }
        }
        return count
    }

    /// Change in score against the oldest day in the week chart.
    var scoreChangeThisWeek: Int {
        let calendar = Calendar.current
        guard let past = calendar.date(byAdding: .day, value: -6, to: Date()) else { return 0 }
        let old = history[Self.dayKey(past)] ?? 0
        let today = history[Self.dayKey(Date())] ?? score.total
        return today - old
    }

    var report: WeeklyReport {
        let calendar = Calendar.current
        let weekSessions = workoutsThisWeek
        let recentSleep = sleepLog.suffix(7)
        let avgSleep = recentSleep.isEmpty ? 0 : recentSleep.reduce(0) { $0 + $1.hours } / Double(recentSleep.count)
        let scored = weekScores.map(\.value).filter { $0 > 0 }
        let avgScore = scored.isEmpty ? 0 : Int((scored.reduce(0, +) / Double(scored.count)).rounded())

        let headline: String
        if weekSessions == 0 {
            headline = "No sessions logged this week yet."
        } else if avgSleep >= sleepGoalHours - 0.25 {
            headline = "\(weekSessions) sessions and \(String(format: "%.1f", avgSleep)) h sleep on average."
        } else {
            headline = "\(weekSessions) sessions this week. Sleep is \(String(format: "%.1f", max(sleepGoalHours - avgSleep, 0))) h under your goal."
        }

        let focus = proteinLeft < 1
            ? "Protein goal reached today. Keep water steady."
            : "\(Int(proteinLeft)) g protein left today."

        return WeeklyReport(
            workouts: weekSessions,
            avgSleep: avgSleep,
            avgCalories: caloriesEaten,
            avgScore: avgScore,
            headline: headline,
            focus: focus
        )
    }

    // MARK: Score engine

    func recompute() {
        let bodyValue = min(Double(todayWorkoutMinutes) / 45, 1)
        let sleepValue = targetRatio(Double(sleepScore), 100)
        let dietValue = caloriesCloseness()
        let habitRatio = habits.isEmpty ? 0 : Double(habitsDone) / Double(habits.count)
        let mindValue = min(Double(focusMinutesToday) / 60 + habitRatio * 0.4, 1.2)

        let fresh = DailyScore(
            body: Int((bodyValue * 100).rounded()),
            sleep: Int((sleepValue * 100).rounded()),
            diet: Int((dietValue * 100).rounded()),
            mind: Int((min(mindValue, 1) * 100).rounded())
        )
        score = fresh

        let key = Self.dayKey(Date())
        history[key] = fresh.total
        pruneHistory()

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

        let calendar = Calendar.current
        weekScores = (0..<7).map { index in
            let date = calendar.date(byAdding: .day, value: index - 6, to: Date()) ?? Date()
            return ChartPoint(label: DateText.weekday(date), value: Double(history[Self.dayKey(date)] ?? 0))
        }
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

    // MARK: Day change

    /// Water and checkmarks are daily. They start again on a new day.
    func refreshDayIfNeeded() {
        let key = Self.dayKey(Date())
        guard dayStamp != key else { return }
        dayStamp = key
        water = 0
        for index in habits.indices { habits[index].doneToday = false }
        for index in skinSteps.indices { skinSteps[index].done = false }
        for index in postureChecks.indices { postureChecks[index].done = false }
        recompute()
        saveNow()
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
        saveNow()
        Haptics.success()
    }

    func deleteWorkout(_ id: UUID) {
        workouts.removeAll { $0.id == id }
        recompute()
        saveNow()
        Haptics.impact(.light)
    }

    func logMeal(name: String, slot: MealSlot, calories: Int, protein: Double, carbs: Double, fat: Double) {
        let meal = MealEntry(
            name: name.isEmpty ? "Quick meal" : name,
            slot: slot,
            date: Date(),
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat
        )
        meals.append(meal)
        recompute()
        saveNow()
        Haptics.impact(.light)
    }

    func deleteMeal(_ id: UUID) {
        meals.removeAll { $0.id == id }
        recompute()
        saveNow()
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
        saveNow()
        Haptics.success()
    }

    func addWater() {
        guard water < waterGoal + 4 else { return }
        water += 1
        Haptics.impact(.light)
        recompute()
        saveNow()
    }

    func removeWater() {
        guard water > 0 else { return }
        water -= 1
        recompute()
        saveNow()
    }

    func toggleHabit(_ id: UUID) {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return }
        habits[index].doneToday.toggle()
        if habits[index].doneToday {
            habits[index].streak += 1
            Haptics.impact(.light)
        }
        recompute()
        saveNow()
    }

    func toggleSkinStep(_ id: UUID) {
        guard let index = skinSteps.firstIndex(where: { $0.id == id }) else { return }
        skinSteps[index].done.toggle()
        Haptics.impact(.light)
        saveNow()
    }

    func togglePostureCheck(_ id: UUID) {
        guard let index = postureChecks.firstIndex(where: { $0.id == id }) else { return }
        postureChecks[index].done.toggle()
        Haptics.impact(.light)
        saveNow()
    }

    func addFocusSession(minutes: Int, label: String) {
        focusSessions.append(FocusSession(label: label, minutes: minutes, date: Date()))
        recompute()
        saveNow()
        Haptics.success()
    }

    func updateTargets(calories: Int, protein: Double, carbs: Double, fat: Double) {
        targets = MacroTargets(calories: calories, protein: protein, carbs: carbs, fat: fat)
        recompute()
        saveNow()
    }

    func completeOnboarding(name: String, sleepGoal: Double, weight: Double) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = trimmed
        sleepGoalHours = sleepGoal
        weightKg = weight
        if !measurements.isEmpty {
            measurements[measurements.count - 1].weightKg = weight
        }
        hasOnboarded = true
        recompute()
        saveNow()
    }

    func resetOnboarding() {
        hasOnboarded = false
        UserDefaults.standard.removeObject(forKey: "peaklife.onboarded")
        saveNow()
    }

    // MARK: Persistence

    func saveNow() {
        let state = SavedState(
            version: 1,
            onboarded: hasOnboarded,
            name: name,
            goals: goals.map(\.rawValue),
            day: dayStamp,
            history: history,
            sleepGoal: sleepGoalHours,
            water: water,
            waterGoal: waterGoal,
            weight: weightKg,
            calories: targets.calories,
            protein: targets.protein,
            carbs: targets.carbs,
            fat: targets.fat,
            notifications: notificationsOn,
            healthSync: healthSyncOn,
            privatePhotos: privatePhotosOn,
            meals: meals.map {
                SavedMeal(
                    name: $0.name,
                    slot: $0.slot.rawValue,
                    date: $0.date,
                    calories: $0.calories,
                    protein: $0.protein,
                    carbs: $0.carbs,
                    fat: $0.fat
                )
            },
            workouts: workouts.map {
                SavedWorkout(
                    title: $0.title,
                    focus: $0.focus,
                    date: $0.date,
                    durationMin: $0.durationMin,
                    calories: $0.calories,
                    exercises: $0.exercises.map {
                        SavedExercise(name: $0.name, sets: $0.sets, reps: $0.reps, weightKg: $0.weightKg)
                    }
                )
            },
            sleep: sleepLog.map {
                SavedSleep(
                    date: $0.date,
                    hours: $0.hours,
                    deepHours: $0.deepHours,
                    remHours: $0.remHours,
                    score: $0.score,
                    bedtime: $0.bedtime,
                    wake: $0.wake
                )
            },
            habits: habits.map { SavedHabit(title: $0.title, streak: $0.streak, done: $0.doneToday) },
            skin: skinSteps.map { SavedStep(title: $0.title, done: $0.done) },
            posture: postureChecks.map { SavedStep(title: $0.title, done: $0.done) },
            focus: focusSessions.map { SavedFocus(label: $0.label, minutes: $0.minutes, date: $0.date) }
        )

        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: Self.stateKey)
        }
    }

    private func apply(_ saved: SavedState) {
        hasOnboarded = saved.onboarded
        name = saved.name
        goals = saved.goals.compactMap { GoalKind(rawValue: $0) }
        dayStamp = saved.day
        history = saved.history
        sleepGoalHours = saved.sleepGoal
        water = saved.water
        waterGoal = saved.waterGoal
        weightKg = saved.weight
        targets = MacroTargets(calories: saved.calories, protein: saved.protein, carbs: saved.carbs, fat: saved.fat)
        notificationsOn = saved.notifications
        healthSyncOn = saved.healthSync
        privatePhotosOn = saved.privatePhotos

        workouts = saved.workouts.map {
            WorkoutLog(
                title: $0.title,
                focus: $0.focus,
                date: $0.date,
                durationMin: $0.durationMin,
                calories: $0.calories,
                exercises: $0.exercises.map {
                    ExerciseLog(name: $0.name, sets: $0.sets, reps: $0.reps, weightKg: $0.weightKg)
                }
            )
        }

        meals = saved.meals.map {
            MealEntry(
                name: $0.name,
                slot: MealSlot(rawValue: $0.slot) ?? .snack,
                date: $0.date,
                calories: $0.calories,
                protein: $0.protein,
                carbs: $0.carbs,
                fat: $0.fat
            )
        }

        sleepLog = saved.sleep.map {
            SleepEntry(
                date: $0.date,
                hours: $0.hours,
                deepHours: $0.deepHours,
                remHours: $0.remHours,
                score: $0.score,
                bedtime: $0.bedtime,
                wake: $0.wake
            )
        }

        habits = MockData.habits.map { demo in
            guard let savedHabit = saved.habits.first(where: { $0.title == demo.title }) else { return demo }
            var habit = demo
            habit.streak = savedHabit.streak
            habit.doneToday = savedHabit.done
            return habit
        }

        skinSteps = MockData.skinSteps.map { demo in
            guard let step = saved.skin.first(where: { $0.title == demo.title }) else { return demo }
            var value = demo
            value.done = step.done
            return value
        }

        postureChecks = MockData.postureChecks.map { demo in
            guard let step = saved.posture.first(where: { $0.title == demo.title }) else { return demo }
            var value = demo
            value.done = step.done
            return value
        }

        focusSessions = saved.focus.map {
            FocusSession(label: $0.label, minutes: $0.minutes, date: $0.date)
        }

        measurements = MockData.measurements
        if !measurements.isEmpty {
            measurements[measurements.count - 1].weightKg = saved.weight
        }
    }

    private func seedDemo() {
        workouts = MockData.workouts
        sleepLog = MockData.sleepLog
        meals = MockData.meals
        skinSteps = MockData.skinSteps
        postureChecks = MockData.postureChecks
        habits = MockData.habits
        focusSessions = MockData.focusSessions
        measurements = MockData.measurements
        water = 5
        name = ""
        weightKg = 78

        let calendar = Calendar.current
        let base = [64, 71, 58, 79, 82, 74]
        for (index, value) in base.enumerated() {
            guard let date = calendar.date(byAdding: .day, value: index - 6, to: Date()) else { continue }
            history[Self.dayKey(date)] = value
        }
    }

    private func pruneHistory() {
        let calendar = Calendar.current
        var kept: [String: Int] = [:]
        for offset in 0..<120 {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: Date()) else { continue }
            let key = Self.dayKey(date)
            if let value = history[key] { kept[key] = value }
        }
        history = kept
    }

    static func dayKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
