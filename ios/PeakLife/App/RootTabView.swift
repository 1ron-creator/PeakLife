import SwiftUI
import UIKit

enum AppTab: Hashable {
    case home, gym, sleep, food, progress
}

struct RootTabView: View {
    @State private var tab: AppTab = .home

    init() {
        Self.styleTabBar()
    }

    var body: some View {
        TabView(selection: $tab) {
            HomeView()
                .tag(AppTab.home)
                .tabItem { Label("Home", systemImage: "house.fill") }

            GymView()
                .tag(AppTab.gym)
                .tabItem { Label("Gym", systemImage: "figure.strengthtraining.traditional") }

            SleepView()
                .tag(AppTab.sleep)
                .tabItem { Label("Sleep", systemImage: "moon.stars.fill") }

            NutritionView()
                .tag(AppTab.food)
                .tabItem { Label("Food", systemImage: "fork.knife") }

            ProgressScreen()
                .tag(AppTab.progress)
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
        }
        .tint(AppColor.accent)
    }

    /// Crystal dock look for the native tab bar: translucent, hairline rim, lime selected item.
    private static func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.backgroundColor = UIColor(red: 0.03, green: 0.04, blue: 0.03, alpha: 0.55)
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.10)

        let item = appearance.stackedLayoutAppearance
        item.normal.iconColor = UIColor.white.withAlphaComponent(0.45)
        item.normal.titleTextAttributes = [.foregroundColor: UIColor.white.withAlphaComponent(0.45)]
        item.selected.iconColor = UIColor(AppColor.accent)
        item.selected.titleTextAttributes = [.foregroundColor: UIColor(AppColor.accent)]
        item.inlineLayoutAppearance = item
        item.compactInlineLayoutAppearance = item

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    RootTabView()
        .environmentObject(AppStore())
        .preferredColorScheme(.dark)
}
