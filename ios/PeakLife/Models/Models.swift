import SwiftUI

// MARK: - Core score

struct DailyScore: Hashable {
    var body: Int = 0
    var sleep: Int = 0
    var diet: Int = 0
    var mind: Int = 0

    var total: Int {
        Int((Double(body + sleep + diet + mind) / 4).rounded())
    }

    var label: String {
        switch total {
        case 0..<40: return "Getting started"
        case 40..<60: return "Building"
        case 60..<80: return "On track"
        case 80..<95: return "Strong day"
        default: return "Peak day"
        }
    }
}

struct PillarSummary: Identifiable, Hashable {
    var id: String
    var title: String
    var valueText: String
    var progress: Double
    var tint: Color
    var symbol: String
    var detail: String
}

// MARK: - Goals

enum GoalKind: String, CaseIterable, Identifiable, Hashable {
    case body, face, sleep, diet, mind

    var id: String { rawValue }

    var title: String {
        switch self {
        case .body: return "Body"
        case .face: return "Face"
        case .sleep: return "Sleep"
        case .diet: return "Diet"
        case .mind: return "Focus"
        }
    }

    var symbol: String {
        switch self {
        case .body: return "figure.strengthtraining.traditional"
        case .face: return "face.smiling"
        case .sleep: return "moon.stars.fill"
        case .diet: return "fork.knife"
        case .mind: return "brain.head.profile"
        }
    }

    var tint: Color {
        switch self {
        case .body: return AppColor.body
        case .face: return AppColor.mind
        case .sleep: return AppColor.sleep
        case .diet: return AppColor.diet
        case .mind: return AppColor.accent
        }
    }
}

// MARK: - Workouts

struct ExerciseItem: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var muscle: String
    var symbol: String
}

struct ExerciseLog: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var sets: Int
    var reps: Int
    var weightKg: Double

    var volume: Double { Double(sets * reps) * weightKg }
}

struct WorkoutLog: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var focus: String
    var date: Date
    var durationMin: Int
    var calories: Int
    var exercises: [ExerciseLog]

    var volume: Double {
        exercises.reduce(0) { $0 + $1.volume }
    }
}

// MARK: - Sleep

struct SleepEntry: Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var hours: Double
    var deepHours: Double
    var remHours: Double
    var score: Int
    var bedtime: String
    var wake: String
}

// MARK: - Nutrition

enum MealSlot: String, CaseIterable, Identifiable, Hashable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snack"
        }
    }

    var symbol: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}

struct MealEntry: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var slot: MealSlot
    var date: Date = Date()
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
}

struct MacroTargets: Hashable {
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
}

// MARK: - Appearance and habits

struct SkinStep: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var time: String
    var done: Bool
}

struct PostureCheck: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var minutes: Int
    var done: Bool
}

struct Habit: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var symbol: String
    var streak: Int
    var targetPerWeek: Int
    var doneToday: Bool
    var tint: Color
}

struct FocusSession: Identifiable, Hashable {
    var id = UUID()
    var label: String
    var minutes: Int
    var date: Date
}

// MARK: - Progress

struct Measurement: Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var weightKg: Double
    var bodyFat: Double
    var waistCm: Double
}

struct WeeklyReport: Hashable {
    var workouts: Int
    var avgSleep: Double
    var avgCalories: Int
    var avgScore: Int
    var headline: String
    var focus: String
}

// MARK: - Format

enum Format {
    static func hours(_ value: Double) -> String {
        let totalMinutes = Int((value * 60).rounded())
        return "\(totalMinutes / 60)h \(totalMinutes % 60)m"
    }

    static func shortHours(_ value: Double) -> String {
        String(format: "%.1fh", value)
    }

    static func km(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    static func weight(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    static func duration(_ minutes: Int) -> String {
        if minutes >= 60 {
            return "\(minutes / 60)h \(minutes % 60)m"
        }
        return "\(minutes)m"
    }
}

// MARK: - Dates

enum DateText {
    static let longFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE d MMMM"
        return f
    }()

    static let shortFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        return f
    }()

    static let weekdayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEEE"
        return f
    }()

    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f
    }()

    static func long(_ date: Date) -> String { longFormatter.string(from: date) }
    static func short(_ date: Date) -> String { shortFormatter.string(from: date) }
    static func weekday(_ date: Date) -> String { weekdayFormatter.string(from: date) }
    static func day(_ date: Date) -> String { dayFormatter.string(from: date) }

    static func relative(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        return short(date)
    }
}
