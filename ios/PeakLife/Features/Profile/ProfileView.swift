import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        SheetShell(title: "Profile", subtitle: "Goals, targets and settings.") {
            identityCard
            goalsCard
            targetsCard
            settingsCard
            resetCard
        }
    }

    private var identityCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [AppColor.accent.opacity(0.9), AppColor.accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 58, height: 58)
                    .overlay(Circle().strokeBorder(AppColor.strokeStrong, lineWidth: 1))
                if hasName {
                    Text(avatarInitial)
                        .font(.display(24, .semibold))
                        .foregroundStyle(AppColor.inkOnAccent)
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppColor.inkOnAccent)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                TextField("Your name", text: $store.name)
                    .font(.display(17, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .accessibilityLabel("Your name")
                Text("\(store.streak) day streak · \(store.workouts.count) sessions")
                    .font(.display(11, .regular))
                    .foregroundStyle(AppColor.textTertiary)
            }

            Spacer(minLength: 0)
        }
        .card(elevated: true)
    }

    private var hasName: Bool {
        !store.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var avatarInitial: String {
        String(store.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1)).uppercased()
    }

    private var goalsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "My goals")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GoalKind.allCases) { goal in
                        Chip(title: goal.title, isSelected: store.goals.contains(goal)) {
                            withAnimation(Motion.spring) { toggleGoal(goal) }
                        }
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollClipDisabled()
        }
        .card()
    }

    private func toggleGoal(_ goal: GoalKind) {
        var updated = store.goals
        if let index = updated.firstIndex(of: goal) {
            updated.remove(at: index)
        } else {
            updated.append(goal)
        }
        store.goals = GoalKind.allCases.filter { updated.contains($0) }
    }

    private var targetsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Daily targets")

            targetRow(title: "Calories", value: "\(store.targets.calories) kcal", tint: AppColor.diet) {
                store.updateTargets(
                    calories: min(store.targets.calories + 100, 4000),
                    protein: store.targets.protein,
                    carbs: store.targets.carbs,
                    fat: store.targets.fat
                )
            } decrement: {
                store.updateTargets(
                    calories: max(store.targets.calories - 100, 1200),
                    protein: store.targets.protein,
                    carbs: store.targets.carbs,
                    fat: store.targets.fat
                )
            }

            targetRow(title: "Protein", value: "\(Int(store.targets.protein)) g", tint: AppColor.accent) {
                store.updateTargets(
                    calories: store.targets.calories,
                    protein: min(store.targets.protein + 10, 300),
                    carbs: store.targets.carbs,
                    fat: store.targets.fat
                )
            } decrement: {
                store.updateTargets(
                    calories: store.targets.calories,
                    protein: max(store.targets.protein - 10, 40),
                    carbs: store.targets.carbs,
                    fat: store.targets.fat
                )
            }

            targetRow(title: "Sleep", value: String(format: "%.1f h", store.sleepGoalHours), tint: AppColor.sleep) {
                withAnimation(Motion.spring) {
                    store.sleepGoalHours = min(store.sleepGoalHours + 0.5, 10)
                    store.recompute()
                }
            } decrement: {
                withAnimation(Motion.spring) {
                    store.sleepGoalHours = max(store.sleepGoalHours - 0.5, 5)
                    store.recompute()
                }
            }

            targetRow(title: "Water", value: "\(store.waterGoal) glasses", tint: AppColor.water) {
                withAnimation(Motion.spring) { store.waterGoal = min(store.waterGoal + 1, 16) }
            } decrement: {
                withAnimation(Motion.spring) { store.waterGoal = max(store.waterGoal - 1, 4) }
            }
        }
        .card()
    }

    private func targetRow(
        title: String,
        value: String,
        tint: Color,
        increment: @escaping () -> Void,
        decrement: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 10) {
            Circle().fill(tint).frame(width: 7, height: 7)
            Text(title)
                .font(.display(13, .medium))
                .foregroundStyle(AppColor.textPrimary)
            Spacer(minLength: 8)
            Button(action: decrement) {
                Image(systemName: "minus")
                    .font(.system(size: 10, weight: .bold))
                    .frame(width: Layout.minTap, height: Layout.minTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Text(value)
                .font(.number(13, .semibold))
                .foregroundStyle(AppColor.textSecondary)
                .frame(minWidth: 76)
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

    private var settingsCard: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Privacy")

            toggleRow(title: "Private photos", subtitle: "Face and body progress album", isOn: $store.privatePhotosOn)
        }
        .card()
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.display(13, .medium))
                    .foregroundStyle(AppColor.textPrimary)
                Text(subtitle)
                    .font(.display(10, .regular))
                    .foregroundStyle(AppColor.textTertiary)
            }
        }
        .tint(AppColor.accent)
        .frame(minHeight: 44)
    }

    private var resetCard: some View {
        VStack(spacing: 12) {
            Text("PeakLife 1.0 · local build")
                .font(.display(10, .regular))
                .foregroundStyle(AppColor.textTertiary)

            GhostPillButton(title: "Reset onboarding", systemImage: "arrow.counterclockwise") {
                store.resetOnboarding()
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
