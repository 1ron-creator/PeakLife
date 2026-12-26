import SwiftUI

// MARK: - Shared sheet frame

struct SheetShell<Content: View>: View {
    var title: String
    var subtitle: String? = nil
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.display(24, .semibold))
                            .foregroundStyle(AppColor.textPrimary)
                        if let subtitle = subtitle {
                            Text(subtitle)
                                .font(.display(12, .regular))
                                .foregroundStyle(AppColor.textSecondary)
                        }
                    }
                    Spacer(minLength: 8)
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(AppColor.textSecondary)
                            .frame(width: Layout.minTap, height: Layout.minTap)
                            .glassCapsule(.quiet)
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel("Close")
                }

                content()
            }
            .padding(Layout.screenPadding)
            .padding(.bottom, 24)
        }
        .background {
            ZStack {
                AppColor.sheet
                RadialGradient(
                    colors: [AppColor.accent.opacity(0.10), .clear],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 420
                )
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Appearance

struct AppearanceView: View {
    @EnvironmentObject private var store: AppStore
    @State private var photosUnlocked = false

    var body: some View {
        SheetShell(title: "Appearance", subtitle: "Skin, posture and private progress photos.") {
            PhotoHero(imageName: "PhotoCycle", height: 178) {
                VStack(alignment: .leading, spacing: 4) {
                    TagLabel(text: "Daily readiness")
                    Text("Move well, recover well")
                        .font(.display(19, .semibold))
                        .foregroundStyle(Color.white)
                }
            }

            skinCard
            postureCard
            photoCard
        }
    }

    private var skinCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Skin routine")
                        .font(.display(16, .semibold))
                    Text("\(store.skinDone) of \(store.skinSteps.count) steps done")
                        .font(.display(11, .regular))
                        .foregroundStyle(AppColor.textSecondary)
                }
                Spacer()
                ZStack {
                    ProgressRing(
                        progress: store.skinSteps.isEmpty ? 0 : Double(store.skinDone) / Double(store.skinSteps.count),
                        lineWidth: 5,
                        tint: AppColor.mind
                    )
                    .frame(width: 40, height: 40)
                    Text("\(Int(skinPercent))%")
                        .font(.number(9, .semibold))
                }
            }

            ForEach(store.skinSteps) { step in
                HStack(spacing: 10) {
                    Text(step.time)
                        .font(.number(9, .semibold))
                        .foregroundStyle(AppColor.mind)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppColor.mind.opacity(0.14)))

                    Text(step.title)
                        .font(.display(13, .medium))
                        .foregroundStyle(step.done ? AppColor.textTertiary : AppColor.textPrimary)

                    Spacer(minLength: 0)

                    Button {
                        withAnimation(Motion.spring) { store.toggleSkinStep(step.id) }
                    } label: {
                        CheckCircle(isOn: step.done, tint: AppColor.mind)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(step.title), \(step.done ? "done" : "not done")")
                }
            }
        }
        .card(elevated: true)
    }

    private var skinPercent: Double {
        guard !store.skinSteps.isEmpty else { return 0 }
        return Double(store.skinDone) / Double(store.skinSteps.count) * 100
    }

    private var postureCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Posture · 9 min")

            ForEach(store.postureChecks) { check in
                HStack(spacing: 10) {
                    Image(systemName: "figure.stand")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColor.accent)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(AppColor.accent.opacity(0.12)))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(check.title)
                            .font(.display(13, .medium))
                        Text("\(check.minutes) min")
                            .font(.display(10, .regular))
                            .foregroundStyle(AppColor.textTertiary)
                    }
                    Spacer(minLength: 0)
                    Button {
                        withAnimation(Motion.spring) { store.togglePostureCheck(check.id) }
                    } label: {
                        CheckCircle(isOn: check.done, tint: AppColor.accent)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(check.title), \(check.done ? "done" : "not done")")
                }
            }
        }
        .card()
    }

    private var photoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Progress photos")

            HStack(spacing: 10) {
                Image(systemName: photosUnlocked ? "photo.on.rectangle.angled" : "lock.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColor.mind)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(AppColor.mind.opacity(0.12)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(photosUnlocked ? "Private album unlocked" : "Locked")
                        .font(.display(13, .semibold))
                    Text("Photos stay on this device and never leave the app.")
                        .font(.display(10, .regular))
                        .foregroundStyle(AppColor.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            GhostPillButton(
                title: photosUnlocked ? "Add photo" : "Unlock album",
                systemImage: photosUnlocked ? "camera.fill" : "lock.open.fill"
            ) {
                withAnimation(Motion.spring) { photosUnlocked.toggle() }
            }
        }
        .card()
    }
}

#Preview {
    AppearanceView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
