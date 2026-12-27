import SwiftUI

enum MockData {
    // MARK: Week history

    static func weekScores(today: Int) -> [ChartPoint] {
        let base: [Double] = [64, 71, 58, 79, 82, 74, Double(today)]
        let letters = ["M", "T", "W", "T", "F", "S", "S"]
        return base.indices.map { index in
            ChartPoint(label: letters[index], value: base[index])
        }
    }

    static var workouts: [WorkoutLog] {
        let calendar = Calendar.current
        func day(_ ago: Int) -> Date {
            calendar.date(byAdding: .day, value: -ago, to: Date()) ?? Date()
        }

        return [
            WorkoutLog(
                title: "Push Day",
                focus: "Chest · Shoulders · Triceps",
                date: day(0),
                durationMin: 52,
                calories: 410,
                exercises: [
                    ExerciseLog(name: "Barbell Bench Press", sets: 4, reps: 8, weightKg: 70),
                    ExerciseLog(name: "Incline Dumbbell Press", sets: 3, reps: 10, weightKg: 22),
                    ExerciseLog(name: "Cable Fly", sets: 3, reps: 12, weightKg: 15)
                ]
            ),
            WorkoutLog(
                title: "Pull Day",
                focus: "Back · Biceps",
                date: day(2),
                durationMin: 48,
                calories: 380,
                exercises: [
                    ExerciseLog(name: "Lat Pulldown", sets: 4, reps: 10, weightKg: 55),
                    ExerciseLog(name: "Barbell Row", sets: 3, reps: 8, weightKg: 60)
                ]
            ),
            WorkoutLog(
                title: "Leg Day",
                focus: "Quads · Glutes",
                date: day(4),
                durationMin: 61,
                calories: 520,
                exercises: [
                    ExerciseLog(name: "Back Squat", sets: 4, reps: 6, weightKg: 90),
                    ExerciseLog(name: "Romanian Deadlift", sets: 3, reps: 10, weightKg: 70)
                ]
            )
        ]
    }

    static var exercises: [ExerciseItem] {
        [
            ExerciseItem(name: "Barbell Bench Press", muscle: "Chest", symbol: "figure.strengthtraining.traditional"),
            ExerciseItem(name: "Back Squat", muscle: "Legs", symbol: "figure.strengthtraining.functional"),
            ExerciseItem(name: "Deadlift", muscle: "Back", symbol: "figure.strengthtraining.traditional"),
            ExerciseItem(name: "Pull Up", muscle: "Back", symbol: "figure.climbing"),
            ExerciseItem(name: "Overhead Press", muscle: "Shoulders", symbol: "figure.strengthtraining.traditional"),
            ExerciseItem(name: "Lunges", muscle: "Legs", symbol: "figure.walk"),
            ExerciseItem(name: "Plank", muscle: "Core", symbol: "figure.core.training"),
            ExerciseItem(name: "Face Pull", muscle: "Shoulders", symbol: "figure.flexibility")
        ]
    }

    // MARK: Sleep

    static var sleepLog: [SleepEntry] {
        let calendar = Calendar.current
        let hours: [Double] = [7.4, 6.8, 8.1, 7.0, 6.2, 7.8, 7.3]
        let scores: [Int] = [82, 71, 90, 76, 64, 86, 80]

        return (0..<7).compactMap { index in
            guard let date = calendar.date(byAdding: .day, value: index - 6, to: Date()) else { return nil }
            return SleepEntry(
                date: date,
                hours: hours[index],
                deepHours: hours[index] * 0.22,
                remHours: hours[index] * 0.21,
                score: scores[index],
                bedtime: index % 2 == 0 ? "23:10" : "23:45",
                wake: index % 2 == 0 ? "06:45" : "07:05"
            )
        }
    }

    // MARK: Nutrition

    static var meals: [MealEntry] {
        [
            MealEntry(name: "Greek yogurt, berries, oats", slot: .breakfast, date: Date(), calories: 420, protein: 28, carbs: 52, fat: 9),
            MealEntry(name: "Grilled chicken and rice", slot: .lunch, date: Date(), calories: 720, protein: 52, carbs: 82, fat: 16)
        ]
    }

    static var skinSteps: [SkinStep] {
        [
            SkinStep(title: "Cleanser", time: "AM", done: true),
            SkinStep(title: "Vitamin C serum", time: "AM", done: true),
            SkinStep(title: "SPF 50", time: "AM", done: false),
            SkinStep(title: "Retinol", time: "PM", done: false)
        ]
    }

    static var postureChecks: [PostureCheck] {
        [
            PostureCheck(title: "Wall slides", minutes: 3, done: false),
            PostureCheck(title: "Chin tucks", minutes: 2, done: false),
            PostureCheck(title: "Hip flexor stretch", minutes: 4, done: false)
        ]
    }

    static var habits: [Habit] {
        [
            Habit(title: "Walk 8,000 steps", symbol: "figure.walk", streak: 12, targetPerWeek: 7, doneToday: true, tint: AppColor.body),
            Habit(title: "No screens after 22:30", symbol: "moon.zzz.fill", streak: 4, targetPerWeek: 6, doneToday: false, tint: AppColor.sleep),
            Habit(title: "Drink 2.5 L water", symbol: "drop.fill", streak: 9, targetPerWeek: 7, doneToday: false, tint: AppColor.water),
            Habit(title: "10 min stretch", symbol: "figure.flexibility", streak: 3, targetPerWeek: 5, doneToday: false, tint: AppColor.mind)
        ]
    }

    static var focusSessions: [FocusSession] {
        [
            FocusSession(label: "Deep work", minutes: 25, date: Date()),
            FocusSession(label: "Reading", minutes: 25, date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
        ]
    }

    static var measurements: [Measurement] {
        let calendar = Calendar.current
        let weights: [Double] = [78.4, 77.9, 78.1, 77.6, 77.8, 77.4]
        return (0..<6).compactMap { index in
            guard let date = calendar.date(byAdding: .weekOfYear, value: index - 5, to: Date()) else { return nil }
            return Measurement(
                date: date,
                weightKg: weights[index],
                bodyFat: 18.6 - Double(index) * 0.2,
                waistCm: 84.0 - Double(index) * 0.4
            )
        }
    }

    static var report: WeeklyReport {
        WeeklyReport(
            workouts: 4,
            avgSleep: 7.2,
            avgCalories: 2180,
            avgScore: 76,
            headline: "Sleep and training are up. Food is the weak link.",
            focus: "Hit 180 g protein on three more days this week."
        )
    }

    static var targets: MacroTargets {
        MacroTargets(calories: 2500, protein: 180, carbs: 260, fat: 75)
    }
}
