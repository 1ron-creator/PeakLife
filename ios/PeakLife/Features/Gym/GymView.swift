import SwiftUI

struct GymView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showLog = false
    @State private var presetExercise: String?

    var body: some View {
        ZStack {
            ScreenCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                    ScreenTitle(title: "Gym", subtitle: "\(sessionsText(store.workouts.count)) · \(Int(store.totalVolume)) kg total volume")

                    PhotoHero(imageName: "PhotoKettlebell", height: 250) {
                        VStack(alignment: .leading, spacing: Layout.sp2) {
                            TagLabel(text: "This week")
                            Text("Build the base")
                                .font(.display(26, .semibold))
                                .tracking(-0.78)
                                .foregroundStyle(Color.white)
                            Text("\(sessionsText(store.workoutsThisWeek)) this week · \(Int(store.totalVolume)) kg total")
                                .font(.display(12, .regular))
                                .foregroundStyle(Color.white.opacity(0.78))
                        }
                    }

                    PrimaryPillButton(title: "Log a workout", systemImage: "plus") {
                        presetExercise = nil
                        showLog = true
                    }

                    HStack(spacing: 8) {
                        MetricTile(icon: "flame.fill", title: "Calories", value: "\(store.workouts.reduce(0) { $0 + $1.calories })", unit: "kcal", tint: AppColor.diet)
                        MetricTile(icon: "dumbbell.fill", title: "Volume", value: "\(Int(store.totalVolume / 100) / 10)", unit: "t", tint: AppColor.body)
                        MetricTile(icon: "clock.fill", title: "Time", value: "\(store.workouts.reduce(0) { $0 + $1.durationMin })", unit: "min")
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Exercise library")

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(store.exerciseFilters, id: \.self) { filter in
                                    Chip(title: filter, isSelected: store.exerciseFilter == filter) {
                                        withAnimation(Motion.spring) { store.exerciseFilter = filter }
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .scrollClipDisabled()

                        VStack(spacing: 0) {
                            ForEach(store.filteredExercises) { exercise in
                                Button {
                                    presetExercise = exercise.name
                                    showLog = true
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: exercise.symbol)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(AppColor.body)
                                            .frame(width: 32, height: 32)
                                            .background(Circle().fill(AppColor.body.opacity(0.12)))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(exercise.name)
                                                .font(.display(13, .medium))
                                                .foregroundStyle(AppColor.textPrimary)
                                            Text(exercise.muscle)
                                                .font(.display(10, .regular))
                                                .foregroundStyle(AppColor.textTertiary)
                                        }
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(AppColor.textTertiary)
                                    }
                                    .frame(minHeight: 48)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Log \(exercise.name)")

                                if exercise.id != store.filteredExercises.last?.id {
                                    Divider().overlay(AppColor.stroke)
                                }
                            }
                        }
                    }
                    .card()

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Recent sessions")

                        if store.workouts.isEmpty {
                            EmptyHint(icon: "figure.strengthtraining.traditional", title: "No sessions yet", message: "Log your first workout to start a streak.")
                        } else {
                            ForEach(store.workouts) { workout in
                                workoutRow(workout)
                            }
                        }
                    }
                    .card()
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $showLog) {
            WorkoutLogSheet(preset: presetExercise)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
    }

    private func sessionsText(_ count: Int) -> String {
        "\(count) session\(count == 1 ? "" : "s")"
    }

    private func workoutRow(_ workout: WorkoutLog) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 2) {
                Text(DateText.day(workout.date))
                    .font(.number(15, .bold))
                    .foregroundStyle(AppColor.textPrimary)
                Text(DateText.weekday(workout.date))
                    .font(.display(9, .medium))
                    .foregroundStyle(AppColor.textTertiary)
            }
            .frame(width: 34)

            VStack(alignment: .leading, spacing: 4) {
                Text(workout.title)
                    .font(.display(14, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
                Text(workout.focus)
                    .font(.display(11, .regular))
                    .foregroundStyle(AppColor.textTertiary)
                HStack(spacing: 10) {
                    Text("\(workout.durationMin) min")
                    Text("\(Int(workout.volume)) kg")
                    Text("\(workout.calories) kcal")
                }
                .font(.number(10, .medium))
                .foregroundStyle(AppColor.textSecondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .contextMenu {
            Button(role: .destructive) {
                store.deleteWorkout(workout.id)
            } label: {
                Label("Delete session", systemImage: "trash")
            }
        }
    }
}

// MARK: - Workout log

struct WorkoutLogSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = "Push Day"
    @State private var focus = "Chest · Shoulders"
    @State private var duration = 45
    @State private var calories = 380
    @State private var draft: [ExerciseLog] = []
    @State private var selectedExercise: String
    @State private var sets = 3
    @State private var reps = 10
    @State private var weight = 60.0

    init(preset: String? = nil) {
        _selectedExercise = State(initialValue: preset ?? "Barbell Bench Press")
    }

    var body: some View {
        SheetShell(title: "Log a workout", subtitle: "Add sets and save the session.") {
            PhotoHero(imageName: "HeroGym", height: 150) {
                VStack(alignment: .leading, spacing: 4) {
                    TagLabel(text: "Session")
                    Text("Train hard, then log it")
                        .font(.display(18, .semibold))
                        .foregroundStyle(Color.white)
                }
            }

            VStack(spacing: 14) {
                inputRow(title: "Session", text: $title, placeholder: "Push day")
                inputRow(title: "Focus", text: $focus, placeholder: "Chest · Shoulders")

                HStack(spacing: 8) {
                    MetricTile(icon: "clock.fill", title: "Time", value: "\(duration)", unit: "min")
                    MetricTile(icon: "flame.fill", title: "Burn", value: "\(calories)", unit: "kcal", tint: AppColor.diet)
                }

                Stepper("Duration \(duration) min", value: $duration, in: 10...180, step: 5)
                    .font(.display(13, .medium))
                    .tint(AppColor.accent)

                Stepper("Calories \(calories) kcal", value: $calories, in: 50...1500, step: 20)
                    .font(.display(13, .medium))
                    .tint(AppColor.accent)
            }
            .card()

            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Exercises")

                Menu {
                    ForEach(store.exercises) { exercise in
                        Button(exercise.name) { selectedExercise = exercise.name }
                    }
                } label: {
                    HStack {
                        Text(selectedExercise)
                            .font(.display(13, .medium))
                            .foregroundStyle(AppColor.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(AppColor.textTertiary)
                    }
                    .padding(.horizontal, Layout.nestedPadding)
                    .frame(minHeight: 46)
                    .glass(.quiet, radius: Layout.radiusXS)
                }

                HStack(spacing: 8) {
                    stepperBox(title: "Sets", value: "\(sets)") {
                        sets = min(sets + 1, 10)
                    } decrement: {
                        sets = max(sets - 1, 1)
                    }

                    stepperBox(title: "Reps", value: "\(reps)") {
                        reps = min(reps + 1, 30)
                    } decrement: {
                        reps = max(reps - 1, 1)
                    }

                    stepperBox(title: "Kg", value: Format.weight(weight)) {
                        weight = min(weight + 2.5, 300)
                    } decrement: {
                        weight = max(weight - 2.5, 0)
                    }
                }

                GhostPillButton(title: "Add set", systemImage: "plus") {
                    draft.append(ExerciseLog(name: selectedExercise, sets: sets, reps: reps, weightKg: weight))
                    Haptics.impact(.light)
                }

                if !draft.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(draft) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.display(12, .medium))
                                    Text("\(item.sets) × \(item.reps) · \(Format.weight(item.weightKg)) kg")
                                        .font(.number(10, .regular))
                                        .foregroundStyle(AppColor.textTertiary)
                                }
                                Spacer()
                                Button {
                                    draft.removeAll { $0.id == item.id }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(AppColor.textTertiary)
                                        .frame(width: Layout.minTap, height: Layout.minTap)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Remove \(item.name)")
                            }
                            .frame(minHeight: Layout.minTap)
                        }
                    }
                }
            }
            .card()

            PrimaryPillButton(title: "Save workout", systemImage: "checkmark") {
                store.logWorkout(
                    title: title,
                    focus: focus,
                    durationMin: duration,
                    calories: calories,
                    exercises: draft
                )
                dismiss()
            }
        }
    }

    private func stepperBox(title: String, value: String, increment: @escaping () -> Void, decrement: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.display(10, .medium))
                .foregroundStyle(AppColor.textTertiary)
            Text(value)
                .font(.number(16, .semibold))
            HStack(spacing: 4) {
                Button(action: decrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: Layout.minTap, height: Layout.minTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Button(action: increment) {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: Layout.minTap, height: Layout.minTap)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Layout.sp2)
        .glass(.quiet, radius: Layout.radiusXS)
    }

    private func inputRow(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.display(10, .semibold))
                .foregroundStyle(AppColor.textTertiary)
                .textCase(.uppercase)
                .tracking(0.6)
            TextField(placeholder, text: text)
                .font(.display(14, .medium))
                .foregroundStyle(AppColor.textPrimary)
                .padding(.horizontal, Layout.sp3)
                .frame(minHeight: 44)
                .glass(.quiet, radius: Layout.radiusXS)
        }
    }
}

#Preview {
    GymView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
