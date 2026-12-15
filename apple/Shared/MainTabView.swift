import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("오늘", systemImage: "house") {
                tabContent("오늘")
            }
            Tab("기록", systemImage: "doc.text") {
                tabContent("기록")
            }
            Tab("설정", systemImage: "gearshape") {
                tabContent("설정")
            }
        }
        #if os(watchOS)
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
