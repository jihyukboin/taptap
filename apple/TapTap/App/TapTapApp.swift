import SwiftUI

@main
struct TapTapApp: App {
    @State private var hasContinued = false

    var body: some Scene {
        WindowGroup {
            if hasContinued {
                MainTabView()
            } else {
                OnboardingView { hasContinued = true }
            }
        }
    }
}
