import AppIntents

struct ToggleRecordingIntent: AudioRecordingIntent, LiveActivityIntent {
    static let title: LocalizedStringResource = "녹음 전환"
    static let description = IntentDescription("녹음을 시작하거나 중지합니다. 녹음이 끝나면 기기에 저장하고 전사합니다.")
    static var authenticationPolicy: IntentAuthenticationPolicy { .alwaysAllowed }
    static var supportedModes: IntentModes { .background }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let started = try await RecordingSession.shared.toggle(fromShortcut: true)
        return .result(dialog: started ? "녹음을 시작했습니다." : "녹음을 중지했습니다.")
    }
}

struct TapTapShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ToggleRecordingIntent(),
            phrases: ["\(.applicationName) 녹음 전환"],
            shortTitle: "녹음 전환",
            systemImageName: "waveform"
        )
    }
}
