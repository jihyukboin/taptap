import SwiftUI

struct RecordingBar: View {
    @Bindable var session: RecordingSession
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            Task { await session.toggleFromApp() }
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
        .alert("마이크 접근이 필요합니다", isPresented: $session.permissionDenied) {
            Button("설정 열기") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("취소", role: .cancel) {}
        } message: {
            Text("설정에서 TapTap의 마이크 접근을 허용해 주세요.")
        }
        .alert("녹음 오류", isPresented: $session.recordingFailed) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(session.failureMessage)
        }
    }
}
