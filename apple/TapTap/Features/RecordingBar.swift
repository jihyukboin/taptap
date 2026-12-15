import AVFAudio
import SwiftUI

@MainActor
@Observable
final class RecordingSession {
    private var engine: AVAudioEngine?
    private(set) var startedAt: Date?
    private(set) var isRequesting = false
    var permissionDenied = false
    var startFailed = false

    func start() async {
        guard !isRequesting, engine == nil else { return }
        isRequesting = true
        defer { isRequesting = false }

        guard await AVAudioApplication.requestRecordPermission() else {
            permissionDenied = true
            return
        }
        guard UIApplication.shared.applicationState != .background else { return }

        let audio = AVAudioSession.sharedInstance()
        do {
            try audio.setCategory(.record, mode: .default)
            try audio.setActive(true)
            let engine = AVAudioEngine()
            let input = engine.inputNode
            try input.installAudioTap(onBus: 0, bufferSize: 1024, format: nil) { _, _ in
                // Discard each buffer until recording storage is implemented.
            }
            self.engine = engine
            try engine.start()
            startedAt = .now
        } catch {
            stop()
            startFailed = true
        }
    }

    func stop() {
        if let engine {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
            self.engine = nil
        }
        startedAt = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func checkInput() {
        if let engine, !engine.isRunning { stop() }
    }
}

struct RecordingBar: View {
    @Bindable var session: RecordingSession
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            if session.startedAt != nil {
                session.stop()
            } else {
                Task { await session.start() }
            }
        } label: {
            HStack {
                if let start = session.startedAt {
                    Text("녹음 중")
                    Text(start, style: .timer)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                } else {
                    Text("녹음을 시작하세요")
                }
                Spacer()
                Image(systemName: session.startedAt == nil ? "record.circle" : "stop.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.red)
            }
            .font(.headline)
            .padding(.horizontal)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(session.isRequesting)
        .accessibilityLabel(session.startedAt == nil ? "녹음 시작" : "녹음 정지")
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, session.startedAt != nil { session.stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.didBecomeInactiveNotification)) { _ in
            if session.startedAt != nil { session.stop() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVAudioEngineConfigurationChange)) { _ in
            session.checkInput()
        }
        .alert("마이크 접근이 필요합니다", isPresented: $session.permissionDenied) {
            Button("설정 열기") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("취소", role: .cancel) {}
        } message: {
            Text("설정에서 TapTap의 마이크 접근을 허용해 주세요.")
        }
        .alert("녹음을 시작할 수 없습니다", isPresented: $session.startFailed) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("마이크 연결 상태를 확인하고 다시 시도해 주세요.")
        }
    }
}
