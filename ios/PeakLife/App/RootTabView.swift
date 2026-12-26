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

    /// Paper tab bar: warm off-white, one hairline, deep-green selected item.
    private static func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppColor.canvas)
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.10)

        styleItems(appearance.stackedLayoutAppearance)
        styleItems(appearance.inlineLayoutAppearance)
        styleItems(appearance.compactInlineLayoutAppearance)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    private static func styleItems(_ item: UITabBarItemAppearance) {
        let dim = UIColor(AppColor.textTertiary)
        let lime = UIColor(AppColor.accent)
        item.normal.iconColor = dim
        item.normal.titleTextAttributes = [.foregroundColor: dim]
        item.selected.iconColor = lime
        item.selected.titleTextAttributes = [.foregroundColor: lime]
    }
}

#Preview {
    RootTabView()
        .environmentObject(AppStore())
        .preferredColorScheme(.light)
}
