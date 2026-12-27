import SwiftUI

struct ProgressScreen: View {
    @EnvironmentObject private var store: AppStore
    @State private var showProfile = false
    @State private var showAppearance = false

    var body: some View {
        ZStack {
            ScreenCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                    header
                    photoHero
                    scoreCard
                    workoutsCard
                    reportCard
                    careCard
                    photosCard
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
        .sheet(isPresented: $showAppearance) {
            AppearanceView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Layout.radiusXL)
                .presentationBackground(AppColor.sheet)
        }
    }

    private var careCard: some View {
        Button {
            showAppearance = true
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Skin & posture")
                        .font(.display(TypeScale.body, .semibold))
                        .foregroundStyle(AppColor.textPrimary)
                    Text("Daily care steps and focus sessions")
                        .font(.display(TypeScale.small, .regular))
                        .foregroundStyle(AppColor.textSecondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColor.textTertiary)
            }
            .card()
        }
        .buttonStyle(PressableStyle())
    }

    private var header: some View {
        HStack(alignment: .top) {
            ScreenTitle(title: "Progress", subtitle: "Last 7 days vs your goals")
            Spacer(minLength: 8)
            Button {
                showProfile = true
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 26, weight: .regular))
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(width: Layout.minTap, height: Layout.minTap)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open profile")
        }
    }

    private var photoHero: some View {
        PhotoHero(imageName: "PhotoPushup", height: 230) {
            VStack(alignment: .leading, spacing: 5) {
                TagLabel(text: "This week")
                Text("Show up every day")
                    .font(.display(21, .semibold))
                    .foregroundStyle(Color.white)
                Text("Each session and each night of sleep feeds your score.")
                    .font(.display(11, .regular))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var scoreCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily score")
                    .font(.display(14, .semibold))
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: store.scoreChangeThisWeek >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 9, weight: .bold))
                    Text("\(store.scoreChangeThisWeek >= 0 ? "+" : "")\(store.scoreChangeThisWeek) vs 7 days ago")
                        .font(.number(10, .semibold))
                }
                .foregroundStyle(store.scoreChangeThisWeek >= 0 ? AppColor.accent : AppColor.danger)
            }

            ScoreLine(points: store.weekScores, tint: AppColor.accent, height: 132)

            HStack(spacing: 6) {
                ForEach(store.weekScores) { point in
                    Text(point.label)
                        .font(.number(9, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .card(elevated: true)
    }

    private var measurementRow: some View {
        HStack(spacing: 8) {
            MetricTile(icon: "scalemass.fill", title: "Weight", value: Format.weight(store.measurements.last?.weightKg ?? 0), unit: "kg", tint: AppColor.accent)
            MetricTile(icon: "percent", title: "Body fat", value: String(format: "%.1f", store.measurements.last?.bodyFat ?? 0), unit: "%", tint: AppColor.body)
            MetricTile(icon: "ruler.fill", title: "Waist", value: String(format: "%.0f", store.measurements.last?.waistCm ?? 0), unit: "cm", tint: AppColor.sleep)
        }
    }

    private var workoutsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Training load")
            WeekBars(
                values: store.weekScores.map(\.value),
                labels: store.weekScores.map(\.label),
                tint: AppColor.body,
                height: 84
            )
            HStack {
                Text("\(store.workouts.count) sessions logged")
                    .font(.display(10, .medium))
                    .foregroundStyle(AppColor.textTertiary)
                Spacer()
                Text("\(Int(store.totalVolume)) kg volume")
                    .font(.number(10, .medium))
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .card()
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "chart.bar.doc.horizontal.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColor.accent)
                Text("Weekly report")
                    .font(.display(14, .semibold))
                Spacer()
                TagLabel(text: "This week")
            }

            Text(store.report.headline)
                .font(.display(15, .semibold))
                .foregroundStyle(AppColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                MetricTile(icon: "figure.strengthtraining.traditional", title: "Sessions", value: "\(store.report.workouts)")
                MetricTile(icon: "moon.fill", title: "Sleep", value: String(format: "%.1f", store.report.avgSleep), unit: "h", tint: AppColor.sleep)
            }
            HStack(spacing: 8) {
                MetricTile(icon: "flame.fill", title: "Intake", value: "\(store.report.avgCalories)", unit: "kcal", tint: AppColor.diet)
                MetricTile(icon: "star.fill", title: "Avg score", value: "\(store.report.avgScore)", tint: AppColor.accent)
            }

            Text(store.report.focus)
                .font(.display(12, .regular))
                .foregroundStyle(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private var photosCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Body measurements")

            ForEach(store.measurements) { item in
                HStack {
                    Text(DateText.short(item.date))
                        .font(.display(11, .medium))
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(width: 60, alignment: .leading)
                    Text("\(Format.weight(item.weightKg)) kg")
                        .font(.number(11, .semibold))
                        .foregroundStyle(AppColor.textPrimary)
                    Spacer()
                    Text("\(String(format: "%.1f", item.bodyFat))%")
                        .font(.number(10, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                    Text("\(String(format: "%.0f", item.waistCm)) cm")
                        .font(.number(10, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                        .frame(width: 52, alignment: .trailing)
                }
                .frame(minHeight: 34)

                if item.id != store.measurements.last?.id {
                    Divider().overlay(AppColor.stroke)
                }
            }
        }
        .card()
    }
}

#Preview {
    ProgressScreen()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
