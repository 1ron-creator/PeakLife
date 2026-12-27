import SwiftUI

struct NutritionView: View {
    @EnvironmentObject private var store: AppStore
    @State private var sheet: MealSheetKind?
    @State private var showProfile = false

    private struct MealSheetKind: Identifiable {
        var slot: MealSlot
        var id: String { slot.rawValue }
    }

    var body: some View {
        ZStack {
            ScreenCanvas(glow: AppColor.diet)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                    ScreenTitle(
                        title: "Food",
                        subtitle: "\(store.caloriesLeft) kcal left · \(Int(store.proteinEaten)) g protein"
                    )

                    heroCard
                    macroCard
                    waterCard
                    ForEach(MealSlot.allCases) { slot in
                        slotCard(slot)
                    }
                    suggestionCard
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .sheet(item: $sheet) { kind in
            MealLogSheet(slot: kind.slot)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
    }

    // MARK: Hero

    private var heroCard: some View {
        PhotoHero(imageName: "PhotoMeal", height: 250) {
            VStack(alignment: .leading, spacing: 6) {
                TagLabel(text: "Today")
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(max(store.targets.calories - store.caloriesEaten, 0))")
                        .font(.number(32, .medium))
                        .foregroundStyle(Color.white)
                    Text("kcal left")
                        .font(.display(TypeScale.small, .medium))
                        .foregroundStyle(Color.white.opacity(0.8))
                }
                Text("\(store.caloriesEaten) eaten of \(store.targets.calories) · \(Int(store.proteinEaten)) g protein")
                    .font(.display(11, .medium))
                    .foregroundStyle(Color.white.opacity(0.75))
            }
        }
    }

    // MARK: Macros

    private var macroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Macros", trailing: "Edit targets") {
                showProfile = true
            }

            MacroBar(label: "Protein", value: store.proteinEaten, target: store.targets.protein, tint: AppColor.accent)
            MacroBar(label: "Carbs", value: store.carbsEaten, target: store.targets.carbs, tint: AppColor.diet)
            MacroBar(label: "Fat", value: store.fatEaten, target: store.targets.fat, tint: AppColor.sleep)
        }
        .card()
    }

    // MARK: Water

    private var waterCard: some View {
        PhotoHero(imageName: "PhotoWater", height: 156) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(store.water * 250) ml")
                        .font(.number(24, .bold))
                        .foregroundStyle(Color.white)
                    Text("of \(store.waterGoal * 250) ml · \(store.water) glasses")
                        .font(.display(11, .medium))
                        .foregroundStyle(Color.white.opacity(0.75))
                }

                Spacer(minLength: 8)

                Button {
                    withAnimation(Motion.spring) { store.removeWater() }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: Layout.minTap, height: Layout.minTap)
                        .background(Circle().fill(Color.black.opacity(0.35)))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Remove a glass of water")

                Button {
                    withAnimation(Motion.spring) { store.addWater() }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColor.inkOnAccent)
                        .frame(width: Layout.minTap, height: Layout.minTap)
                        .background(Circle().fill(AppColor.water))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Add a glass of water")
            }
        }
    }

    // MARK: Meal slots

    private func slotCard(_ slot: MealSlot) -> some View {
        let entries = store.meals.filter { $0.slot == slot && Calendar.current.isDateInToday($0.date) }
        let total = entries.reduce(0) { $0 + $1.calories }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: slot.symbol)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColor.diet)
                Text(slot.title)
                    .font(.display(14, .semibold))
                Spacer()
                Text("\(total) kcal")
                    .font(.number(11, .medium))
                    .foregroundStyle(AppColor.textTertiary)
                Button {
                    sheet = MealSheetKind(slot: slot)
                } label: {
                    ZStack {
                        Circle()
                            .fill(AppColor.accent)
                            .frame(width: 32, height: 32)
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppColor.inkOnAccent)
                    }
                    .frame(width: Layout.minTap, height: Layout.minTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Add food to \(slot.title)")
            }

            if entries.isEmpty {
                Text("Nothing logged yet.")
                    .font(.display(11, .regular))
                    .foregroundStyle(AppColor.textTertiary)
            } else {
                ForEach(entries) { entry in
                    HStack(alignment: .top, spacing: 8) {
                        Text(entry.name)
                            .font(.display(12, .regular))
                            .foregroundStyle(AppColor.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Text("\(entry.calories)")
                            .font(.number(11, .medium))
                            .foregroundStyle(AppColor.textPrimary)
                    }
                    .frame(minHeight: 32)
                    .contentShape(Rectangle())
                    .contextMenu {
                        Button(role: .destructive) {
                            store.deleteMeal(entry.id)
                        } label: {
                            Label("Delete meal", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var suggestionCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppColor.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text("Meal idea")
                    .font(.display(11, .semibold))
                    .foregroundStyle(AppColor.textSecondary)
                Text("You need \(store.caloriesLeft) kcal and \(Int(max(store.targets.protein - store.proteinEaten, 0))) g protein. Try salmon, rice and greens.")
                    .font(.display(13, .regular))
                    .foregroundStyle(AppColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .card()
    }
}

// MARK: - Meal log

struct MealLogSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var slot: MealSlot
    @State private var name = ""
    @State private var calories = 500
    @State private var protein = 35.0
    @State private var carbs = 50.0
    @State private var fat = 15.0

    init(slot: MealSlot = .breakfast) {
        _slot = State(initialValue: slot)
    }

    var body: some View {
        SheetShell(title: "Add food", subtitle: "Log a meal and its macros.") {
            PhotoHero(imageName: "PhotoMeal", height: 150) {
                VStack(alignment: .leading, spacing: 4) {
                    TagLabel(text: "Portion")
                    Text("Weigh it, then log it")
                        .font(.display(18, .semibold))
                        .foregroundStyle(Color.white)
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                TextField("What did you eat?", text: $name)
                    .font(.display(TypeScale.body, .medium))
                    .foregroundStyle(AppColor.textPrimary)
                    .padding(.horizontal, Layout.sp3)
                    .frame(minHeight: 46)
                    .glass(.quiet, radius: Layout.radiusXS)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(MealSlot.allCases) { item in
                            Chip(title: item.title, isSelected: slot == item) {
                                withAnimation(Motion.spring) { slot = item }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollClipDisabled()
            }
            .card()

            VStack(spacing: 14) {
                Stepper("Calories \(calories) kcal", value: $calories, in: 50...1500, step: 25)
                    .font(.display(13, .medium))
                    .tint(AppColor.accent)
                Stepper("Protein \(Int(protein)) g", value: $protein, in: 0...200, step: 5)
                    .font(.display(13, .medium))
                    .tint(AppColor.accent)
                Stepper("Carbs \(Int(carbs)) g", value: $carbs, in: 0...400, step: 5)
                    .font(.display(13, .medium))
                    .tint(AppColor.diet)
                Stepper("Fat \(Int(fat)) g", value: $fat, in: 0...150, step: 5)
                    .font(.display(13, .medium))
                    .tint(AppColor.sleep)
            }
            .card()

            PrimaryPillButton(title: "Save food", systemImage: "checkmark") {
                store.logMeal(
                    name: name,
                    slot: slot,
                    calories: calories,
                    protein: protein,
                    carbs: carbs,
                    fat: fat
                )
                dismiss()
            }
        }
    }
}

#Preview {
    NutritionView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
