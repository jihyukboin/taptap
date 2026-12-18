import SwiftUI

struct MainTabView: View {
    #if os(iOS)
    @Environment(\.scenePhase) private var scenePhase
    private let recording = RecordingSession.shared
    #endif

    var body: some View {
        TabView {
            Tab("오늘", systemImage: "house") {
                tabContent("오늘")
            }
            Tab("기록", systemImage: "doc.text") {
                HistoryView()
            }
            Tab("설정", systemImage: "gearshape") {
                tabContent("설정")
            }
        }
        #if os(iOS)
        .tabViewBottomAccessory {
            RecordingBar(session: recording)
        }
        .environment(recording)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { recording.history.retryFailed() }
        }
        #elseif os(watchOS)
        .tabViewStyle(.page)
        #endif
    }

    private func tabContent(_ title: LocalizedStringKey) -> some View {
        NavigationStack {
            Color.clear
                .navigationTitle(title)
                #if os(iOS)
                .navigationBarTitleDisplayMode(.large)
                #endif
        }
    }
}
