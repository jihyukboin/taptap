import SwiftUI

struct HistoryView: View {
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(Self.days.indices, id: \.self) { offset in
                    let records = Self.days[offset].filter {
                        searchText.isEmpty || $0.title.localizedStandardContains(searchText)
                    }
                    if !records.isEmpty {
                        Section(dateTitle(daysAgo: offset)) {
                            ForEach(records, id: \.time) { record in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(record.title)
                                        .font(.body)
                                    Text("\(record.time) · \(Self.durationText(seconds: record.durationSeconds))")
                                        #if os(watchOS)
                                        .font(.caption2)
                                        #else
                                        .font(.subheadline)
                                        #endif
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
            }
            .navigationTitle("기록")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "기록 검색"
            )
            .scrollDismissesKeyboard(.immediately)
            #else
            .searchable(text: $searchText, prompt: "기록 검색")
            #endif
        }
    }

    private func dateTitle(daysAgo: Int) -> String {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return date.formatted(.verbatim("\(year: .padded(4))년 \(month: .twoDigits)월 \(day: .twoDigits)일",
                                         timeZone: .current, calendar: calendar))
    }

    private static func durationText(seconds: Int) -> String {
        var parts: [String] = []
        if seconds >= 3600 { parts.append("\(seconds / 3600)시간") }
        if seconds >= 60 { parts.append("\(seconds / 60 % 60)분") }
        parts.append("\(seconds % 60)초")
        return parts.joined(separator: " ")
    }

    private static let days: [[(title: String, time: String, durationSeconds: Int)]] = [
        [
            ("저녁 산책", "19:30", 42 * 60 + 18),
            ("프로젝트 작업", "14:10", 2 * 3600 + 15 * 60 + 32),
            ("독서", "09:20", 1 * 3600 + 5 * 60 + 12),
            ("아침 스트레칭", "07:05", 12 * 60 + 45)
        ],
        [
            ("영어 회화", "20:15", 35 * 60 + 8),
            ("디자인 시안 정리", "15:40", 1 * 3600 + 24 * 60 + 16),
            ("점심 산책", "12:30", 22 * 60 + 30),
            ("아침 러닝", "06:50", 48 * 60 + 3)
        ],
        [
            ("독서", "21:00", 50 * 60 + 24),
            ("근력 운동", "17:20", 1 * 3600 + 10 * 60 + 5),
            ("프로젝트 작업", "10:30", 2 * 3600 + 8 * 60 + 40),
            ("아침 산책", "08:10", 28 * 60 + 14)
        ]
    ]
}
