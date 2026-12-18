import ActivityKit
import SwiftUI
import WidgetKit

@main
struct RecordingActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RecordingAttributes.self) { context in
            HStack {
                Label("TapTap 녹음 중", systemImage: "waveform")
                    .font(.headline)
                Spacer()
                elapsed(context.state.startedAt)
                    .font(.title2)
            }
            .padding()
            .activityBackgroundTint(.black)
            .foregroundStyle(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("녹음 중", systemImage: "waveform")
                        .foregroundStyle(.red)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    elapsed(context.state.startedAt)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("TapTap · 음성 파일 저장 안 함")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } compactLeading: {
                Image(systemName: "waveform").foregroundStyle(.red)
            } compactTrailing: {
                elapsed(context.state.startedAt).frame(width: 58)
            } minimal: {
                Image(systemName: "waveform").foregroundStyle(.red)
            }
        }
    }

    private func elapsed(_ date: Date) -> some View {
        Text(date, style: .timer)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}
