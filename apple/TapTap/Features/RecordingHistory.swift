import AVFoundation
import Observation
import OSLog
import Speech

@MainActor
@Observable
final class RecordingHistory {
    private(set) var records: [HistoryRecord] = []
    private(set) var transcripts: [URL: String] = [:]
    private let directory: URL
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "TapTap", category: "History")
    private var pending: [URL] = []
    private var failed: Set<URL> = []

    init(directory: URL = URL.applicationSupportDirectory.appending(path: "Recordings")) {
        self.directory = directory
        do {
            let files = try FileManager.default.contentsOfDirectory(
                at: directory, includingPropertiesForKeys: [.creationDateKey]
            )
            for url in files.filter({ $0.pathExtension == "m4a" }).sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
                do {
                    try add(url)
                } catch {
                    log.error("Cannot load recording: \(error.localizedDescription)")
                }
            }
        } catch CocoaError.fileReadNoSuchFile {
            // No recordings yet.
        } catch {
            log.error("Cannot load history: \(error.localizedDescription)")
        }
    }

    func newFile(start: Date) throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: "\(start.timeIntervalSince1970)-\(UUID()).m4a")
    }

    func add(_ url: URL) throws {
        let file = try AVAudioFile(forReading: url)
        guard file.length > 0 else { throw CocoaError(.fileReadCorruptFile) }
        let timestamp = url.lastPathComponent.split(separator: "-").first.flatMap { Double($0) }
        let start = try timestamp.map(Date.init(timeIntervalSince1970:))
            ?? url.resourceValues(forKeys: [.creationDateKey]).creationDate ?? .now
        let time = start.formatted(.verbatim(
            "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
            timeZone: .current, calendar: Calendar(identifier: .gregorian)
        ))
        let record = HistoryRecord(
            date: HistoryRecord.dateLabel(start), title: "새 녹음", time: time,
            seconds: Int(ceil(Double(file.length) / file.fileFormat.sampleRate)),
            summary: "AI 요약 작업이 진행중입니다.", transcript: "전사 중입니다.", audioURL: url
        )
        records.insert(record, at: 0)
        if let text = try? String(contentsOf: url.appendingPathExtension("txt"), encoding: .utf8) {
            transcripts[url] = text
        } else {
            enqueue(url)
        }
    }

    func retryFailed() {
        for url in failed { enqueue(url) }
        failed.removeAll()
    }

    private func enqueue(_ url: URL) {
        transcripts[url] = nil
        pending.append(url)
        guard pending.count == 1 else { return }
        // Only one analyzer at a time, including when restoring interrupted work.
        Task {
            while let next = pending.first {
                do {
                    let text = try await Self.transcribe(next)
                    try text.write(to: next.appendingPathExtension("txt"), atomically: true, encoding: .utf8)
                    transcripts[next] = text
                } catch {
                    log.error("Transcription failed: \(error.localizedDescription)")
                    transcripts[next] = "음성을 전사할 수 없습니다."
                    failed.insert(next)
                }
                pending.removeFirst()
            }
        }
    }

    @concurrent
    private static func transcribe(_ url: URL) async throws -> String {
        guard SpeechTranscriber.isAvailable,
              let locale = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: "ko-KR"))
        else { throw CocoaError(.featureUnsupported) }

        let module = SpeechTranscriber(locale: locale, preset: .transcription)
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
            try await request.downloadAndInstall()
        }
        let analyzer = SpeechAnalyzer(modules: [module])
        let file = try AVAudioFile(forReading: url)
        try await analyzer.start(inputAudioFile: file, finishAfterFile: true)
        var text = ""
        for try await result in module.results where result.isFinal {
            text += String(result.text.characters)
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "인식된 음성이 없습니다." : trimmed
    }
}
