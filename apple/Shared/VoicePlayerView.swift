import AVFAudio
import SwiftUI

struct VoicePlayerView: View {
    let audioURL: URL?
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    #if os(iOS)
    @Environment(RecordingSession.self) private var recording
    #endif
    @State private var player: AVAudioPlayer?
    @State private var position: TimeInterval = 0
    @State private var isPlaying = false
    @State private var levels: [CGFloat] = []
    @GestureState private var preview: TimeInterval?
    @State private var playbackFailed = false

    private var duration: TimeInterval { player?.duration ?? 0 }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: togglePlayback) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
                    .background(Color.primary, in: Circle())
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "일시 정지" : "음성 재생")

            VStack(spacing: 0) {
                waveform
                HStack {
                    Text(time(preview ?? position))
                    Spacer()
                    Text(time(duration.rounded(.up)))
                }
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
            }
        }
        #if os(iOS)
        .disabled(recording.startedAt != nil || recording.isRequesting)
        .onChange(of: recording.startedAt) { _, start in
            if start != nil { pause() }
        }
        #endif
        .task {
            guard player == nil else { return }
            if let url = audioURL ?? Bundle.main.url(forResource: "SampleVoice", withExtension: "m4a") {
                player = try? AVAudioPlayer(contentsOf: url)
                if audioURL == nil {
                    levels = await Self.sampleLevels.value
                } else {
                    levels = await Self.waveformLevels(url)
                }
            }
        }
        .onDisappear { pause() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { pause() }
        }
        .task(id: isPlaying) {
            guard isPlaying, let player else { return }
            while !Task.isCancelled {
                if !player.isPlaying {
                    pause()
                    position = 0
                    player.currentTime = 0
                    return
                }
                position = player.currentTime
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
        .alert("음성을 재생할 수 없습니다", isPresented: $playbackFailed) {
            Button("확인", role: .cancel) {}
        }
    }

    private var waveform: some View {
        GeometryReader { geometry in
            let width = max(geometry.size.width, 1)
            let progress = (preview ?? position) / max(duration, 1)
            Canvas { context, size in
                guard !levels.isEmpty else { return }
                let count = min(levels.count, max(1, Int(width / 4)))
                let step = width / CGFloat(count)
                for i in 0..<count {
                    let start = i * levels.count / count
                    let end = (i + 1) * levels.count / count
                    let amplitude = levels[start..<end].reduce(0, +) / CGFloat(end - start)
                    let height = max(3, min(34, amplitude * 47))
                    let x = (CGFloat(i) + 0.5) * step
                    let rect = CGRect(x: x - 1.25, y: (size.height - height) / 2,
                                      width: 2.5, height: height)
                    let played = x <= width * progress
                    context.fill(Path(roundedRect: rect, cornerRadius: 1.25),
                                 with: .color(.primary.opacity(played ? 1 : 0.32)))
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { point in seek(to: duration * point.x / width) }
            .simultaneousGesture(
                DragGesture(minimumDistance: 6)
                    .updating($preview) { value, state, _ in
                        guard abs(value.translation.width) > abs(value.translation.height) else { return }
                        state = duration * min(max(value.location.x / width, 0), 1)
                    }
                    .onEnded { value in
                        guard abs(value.translation.width) > abs(value.translation.height) else { return }
                        seek(to: duration * value.location.x / width)
                    }
            )
        }
        .frame(height: 44)
        .accessibilityElement()
        .accessibilityLabel("재생 위치")
        .accessibilityValue(time(position))
        .accessibilityAdjustableAction { direction in
            seek(to: position + (direction == .increment ? 5 : -5))
        }
    }

    private func seek(to seconds: TimeInterval) {
        position = min(max(seconds, 0), duration)
        player?.currentTime = position
    }

    // All sample records use the same short mono clip. Decode it once off the main actor.
    private static let sampleLevels = Task.detached(priority: .utility) { () -> [CGFloat] in
        guard let url = Bundle.main.url(forResource: "SampleVoice", withExtension: "m4a") else { return [] }
        return await waveformLevels(url)
    }

    @concurrent
    private static func waveformLevels(_ url: URL) async -> [CGFloat] {
        guard let file = try? AVAudioFile(forReading: url),
              let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 8192)
        else { return [] }

        // Bound memory even for hour-long recordings.
        let strideSize = max(1, Int(file.length) / 512)
        var levels: [CGFloat] = []
        var power: Float = 0
        var count = 0
        while !Task.isCancelled, (try? file.read(into: buffer)) != nil, buffer.frameLength > 0,
              let samples = buffer.floatChannelData?[0] {
            for index in 0..<Int(buffer.frameLength) {
                power += samples[index] * samples[index]
                count += 1
                if count == strideSize {
                    levels.append(CGFloat((power / Float(count)).squareRoot()))
                    count = 0
                    power = 0
                }
            }
        }
        if count > 0 { levels.append(CGFloat((power / Float(count)).squareRoot())) }
        let maximum = levels.max() ?? 0
        return maximum > 0 ? levels.map { $0 / maximum } : levels
    }

    private func togglePlayback() {
        if isPlaying {
            pause()
            return
        }
        guard let player else {
            playbackFailed = true
            return
        }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback)
            try session.setActive(true)
            if position >= duration { player.currentTime = 0 }
            isPlaying = player.play()
            if !isPlaying {
                try? session.setActive(false, options: .notifyOthersOnDeactivation)
                playbackFailed = true
            }
        } catch {
            playbackFailed = true
        }
    }

    private func pause() {
        guard isPlaying else { return }
        player?.pause()
        isPlaying = false
        let session = AVAudioSession.sharedInstance()
        if session.category == .playback {
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    private func time(_ seconds: TimeInterval) -> String {
        Duration.seconds(Int(seconds)).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }
}
