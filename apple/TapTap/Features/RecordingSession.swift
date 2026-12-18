import ActivityKit
import AVFoundation
import Observation
import OSLog
import UIKit

@MainActor
@Observable
final class RecordingSession: NSObject, AVAudioRecorderDelegate {
    static let shared = RecordingSession()

    enum Failure: LocalizedError {
        case busy, permission, activitiesDisabled
        case liveActivity(code: Int)
        case microphone(stage: String, code: Int)

        var errorDescription: String? {
            switch self {
            case .busy: "녹음 상태를 변경하고 있습니다. 잠시 후 다시 시도해 주세요."
            case .permission: "TapTap 앱에서 먼저 마이크 접근을 허용해 주세요."
            case .activitiesDisabled: "설정에서 TapTap의 실시간 현황을 허용해 주세요."
            case let .liveActivity(code): "실시간 현황을 시작할 수 없습니다. (\(code))"
            case let .microphone(stage, code):
                "녹음 시작 실패 · \(stage) (\(code))"
            }
        }
    }

    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "TapTap", category: "Recording")
    let history = RecordingHistory()
    private var recorder: AVAudioRecorder?
    private var activity: Activity<RecordingAttributes>?
    private var activityMonitor: Task<Void, Never>?
    private(set) var startedAt: Date?
    private(set) var isRequesting = false
    var permissionDenied = false
    var recordingFailed = false
    var failureMessage = ""

    private override init() {
        super.init()
        #if DEBUG
        let microphone = AVAudioApplication.shared.recordPermission == .granted
        let activities = ActivityAuthorizationInfo().areActivitiesEnabled
        print("[TapTap] Microphone granted=\(microphone), Live Activities enabled=\(activities)")
        #endif
        for stale in Activity<RecordingAttributes>.activities {
            let id = stale.id
            Task { await Self.endActivity(id: id) }
        }
        // An App Intent can run without a SwiftUI scene on screen.
        Task {
            for await _ in NotificationCenter.default.notifications(named: AVAudioSession.didBecomeInactiveNotification).map({ _ in true }) {
                if startedAt != nil { await stop() }
            }
        }
    }

    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        recordingEnded(url: recorder.url)
    }

    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        recordingEnded(url: recorder.url)
    }

    private nonisolated func recordingEnded(url: URL) {
        Task { @MainActor in
            if recorder?.url == url { await stop() }
        }
    }

    func toggleFromApp() async {
        do {
            _ = try await toggle(fromShortcut: false)
        } catch Failure.permission {
            permissionDenied = true
        } catch {
            failureMessage = error.localizedDescription
            recordingFailed = true
        }
    }

    func toggle(fromShortcut: Bool) async throws -> Bool {
        guard !isRequesting else { throw Failure.busy }
        isRequesting = true
        defer { isRequesting = false }

        if startedAt != nil {
            await stop()
            return false
        }

        if AVAudioApplication.shared.recordPermission != .granted {
            guard !fromShortcut, await AVAudioApplication.requestRecordPermission() else {
                throw Failure.permission
            }
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw Failure.activitiesDisabled
        }

        let start = Date()
        do {
            activity = try Activity.request(
                attributes: RecordingAttributes(),
                content: ActivityContent(state: .init(startedAt: start), staleDate: nil)
            )
        } catch {
            log.error("Live Activity failed: \(error.localizedDescription, privacy: .public)")
            throw Failure.liveActivity(code: (error as NSError).code)
        }

        let audio = AVAudioSession.sharedInstance()
        var stage = "오디오 설정"
        do {
            if fromShortcut {
                // Background activation must not interrupt another app's audio.
                try audio.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers])
            } else {
                try audio.setCategory(.record, mode: .default)
            }
            // Haptic feedback is optional and must not prevent microphone access.
            try? audio.setAllowHapticsAndSystemSoundsDuringRecording(true)
            stage = "세션 활성화"
            try audio.setActive(true)
            stage = "녹음 파일 생성"
            let recorder = try AVAudioRecorder(url: history.newFile(start: start), settings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderBitRateKey: 64000
            ])
            self.recorder = recorder
            recorder.delegate = self
            stage = "녹음 시작"
            guard recorder.record() else { throw CocoaError(.fileWriteUnknown) }
            startedAt = start
            log.info("Microphone started")
            monitorActivity()
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            return true
        } catch {
            let failure = error as NSError
            log.error("\(stage, privacy: .public) failed: \(failure.domain, privacy: .public) \(failure.code)")
            await stop()
            throw Failure.microphone(stage: stage, code: failure.code)
        }
    }

    private func monitorActivity() {
        guard let activity else { return }
        activityMonitor = Task {
            for await state in activity.activityStateUpdates {
                guard self.activity?.id == activity.id else { break }
                if state == .dismissed || state == .ended {
                    await stop()
                    break
                }
            }
        }
    }

    private func stop() async {
        activityMonitor?.cancel()
        activityMonitor = nil
        let finished = recorder
        recorder = nil
        finished?.delegate = nil
        finished?.stop()
        let wasRecording = startedAt != nil
        startedAt = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let endingID = activity?.id
        activity = nil
        if wasRecording, let finished {
            do {
                try history.add(finished.url)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } catch {
                log.error("Unable to save recording: \(error.localizedDescription)")
                failureMessage = "녹음 파일을 확인할 수 없습니다."
                recordingFailed = true
            }
        } else {
            finished?.deleteRecording()
        }
        if let endingID { await Self.endActivity(id: endingID) }
    }

    private nonisolated static func endActivity(id: String) async {
        let activity = Activity<RecordingAttributes>.activities.first { $0.id == id }
        await activity?.end(nil, dismissalPolicy: .immediate)
    }
}
