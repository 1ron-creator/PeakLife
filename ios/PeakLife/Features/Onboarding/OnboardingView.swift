import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore

    @State private var step = 0
    @State private var name = ""
    @State private var goals: Set<GoalKind> = [.body, .sleep, .diet]
    @State private var sleepHours: Double = 8
    @State private var weight: Double = 78

    var body: some View {
        ZStack {
            ScreenCanvas()

            VStack(spacing: 0) {
                progressDots
                    .padding(.top, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        switch step {
                        case 0: welcome
                        case 1: goalStep
                        default: targetStep
                        }
                    }
                    .padding(.horizontal, Layout.screenPadding)
                    .padding(.top, 18)
                    .padding(.bottom, 24)
                }

                bottomBar
            }
        }
    }

    // MARK: Chrome

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(index == step ? Color.clear : AppColor.strokeStrong)
                    .background {
                        if index == step {
                            Capsule(style: .continuous)
                                .fill(LinearGradient(colors: [AppColor.accentBright, AppColor.accentDeep], startPoint: .leading, endPoint: .trailing))
                        }
                    }
                    .overlay(Capsule(style: .continuous).strokeBorder(index == step ? Color.clear : AppColor.stroke, lineWidth: 1))
                    .frame(width: index == step ? 26 : 7, height: 7)
            }
        }
        .animation(Motion.spring, value: step)
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            PrimaryPillButton(title: step == 2 ? "Start PeakLife" : "Continue", systemImage: step == 2 ? "sparkles" : nil) {
                advance()
            }
            .disabled(step == 1 && goals.isEmpty)
            .opacity(step == 1 && goals.isEmpty ? 0.4 : 1)

            if step > 0 {
                Button {
                    withAnimation(Motion.spring) { step -= 1 }
                } label: {
                    Text("Back")
                        .font(.display(13, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Layout.minTap)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Layout.screenPadding)
        .padding(.top, Layout.sp3)
        .padding(.bottom, 16)
        .background {
            LinearGradient(
                colors: [AppColor.canvas.opacity(0), AppColor.canvas.opacity(0.92), AppColor.canvas],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        }
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 18) {
            PhotoHero(imageName: "PhotoRunner", height: 430, bleed: true) {
                VStack(alignment: .leading, spacing: Layout.sp2) {
                    TagLabel(text: "All in one")
                    Text("PeakLife")
                        .font(.display(44, .semibold))
                        .tracking(-1.32)
                        .foregroundStyle(Color.white)
                    Text(Copy.tagline)
                        .font(.display(14, .regular))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                bullet("figure.strengthtraining.traditional", "Train and track every lift")
                bullet("moon.stars.fill", "Sleep, recover and hold a streak")
                bullet("fork.knife", "Food, macros and water in one place")
                bullet("face.smiling", "Skin, posture and private progress photos")
            }
            .padding(.top, 4)
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScreenTitle(title: "What do you want to improve?", subtitle: "Pick at least one. Your daily score follows these.")

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(GoalKind.allCases) { goal in
                    goalCard(goal)
                }
            }
        }
    }

    private var targetStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            ScreenTitle(title: "Set your starting targets", subtitle: "You can change these at any time in Profile.")

            VStack(alignment: .leading, spacing: 8) {
                Text("Your name")
                    .font(.display(14, .medium))
                    .foregroundStyle(AppColor.textPrimary)
                TextField("Your name", text: $name)
                    .font(.display(15, .medium))
                    .foregroundStyle(AppColor.textPrimary)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .padding(.horizontal, Layout.sp3)
                    .frame(minHeight: 46)
                    .glass(.quiet, radius: Layout.radiusXS)
                    .accessibilityLabel("Your name")
            }
            .card()

            VStack(spacing: 14) {
                HStack {
                    Text("Sleep goal")
                        .font(.display(14, .medium))
                    Spacer()
                    Text(String(format: "%.1f h", sleepHours))
                        .font(.number(16, .semibold))
                        .foregroundStyle(AppColor.sleep)
                }
                Slider(value: $sleepHours, in: 6...10, step: 0.5)
                    .tint(AppColor.sleep)
            }
            .card()

            VStack(spacing: 14) {
                HStack {
                    Text("Current weight")
                        .font(.display(14, .medium))
                    Spacer()
                    Text("\(Format.weight(weight)) kg")
                        .font(.number(16, .semibold))
                        .foregroundStyle(AppColor.accent)
                }
                Slider(value: $weight, in: 45...140, step: 0.5)
                    .tint(AppColor.accent)
            }
            .card()

            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text("Your photos and logs stay on this device.")
                    .font(.display(11, .regular))
            }
            .foregroundStyle(AppColor.textTertiary)
        }
    }

    // MARK: Pieces

    private func bullet(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppColor.accent)
                .frame(width: 28, height: 28)
                .background(Circle().fill(AppColor.accent.opacity(0.12)))
            Text(text)
                .font(.display(13, .regular))
                .foregroundStyle(AppColor.textSecondary)
        }
    }

    private func goalCard(_ goal: GoalKind) -> some View {
        let isOn = goals.contains(goal)
        return Button {
            Haptics.impact(.light)
            withAnimation(Motion.spring) {
                if isOn { goals.remove(goal) } else { goals.insert(goal) }
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: goal.symbol)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(goal.tint)
                    Spacer()
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(isOn ? AppColor.accent : AppColor.textTertiary)
                }
                Text(goal.title)
                    .font(.display(15, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Layout.nestedPadding)
            .glass(isOn ? .strong : .quiet, radius: Layout.radiusSM)
            .overlay {
                RoundedRectangle(cornerRadius: Layout.radiusSM, style: .continuous)
                    .strokeBorder(isOn ? goal.tint.opacity(0.55) : Color.clear, lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: Flow

    private func advance() {
        if step < 2 {
            withAnimation(Motion.gentle) { step += 1 }
        } else {
            store.goals = GoalKind.allCases.filter { goals.contains($0) }
            store.completeOnboarding(name: name, sleepGoal: sleepHours, weight: weight)
            Haptics.success()
            withAnimation(Motion.gentle) { store.hasOnboarded = true }
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
