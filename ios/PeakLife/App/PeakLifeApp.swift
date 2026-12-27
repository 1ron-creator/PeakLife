import SwiftUI

@main
struct PeakLifeApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .tint(AppColor.accent)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if store.hasOnboarded {
                RootTabView()
            } else {
                OnboardingView()
            }
        }
        .animation(Motion.gentle, value: store.hasOnboarded)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.refreshDayIfNeeded() }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppStore())
}
