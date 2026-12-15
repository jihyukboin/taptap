import SwiftUI

struct HistoryView: View {
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                #if os(iOS)
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    TextField("기록 검색", text: $searchText)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                    if !searchText.isEmpty {
                        Button("검색어 지우기", systemImage: "xmark.circle.fill") {
                            searchText = ""
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                        .tint(.secondary)
                    }
                }
                #endif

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
                                    Text("\(record.time) · \(record.duration)")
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

    private static let days: [[(title: String, time: String, duration: String)]] = [
        [
            ("저녁 산책", "19:30", "0시간 42분 18초"),
            ("프로젝트 작업", "14:10", "2시간 15분 32초"),
            ("독서", "09:20", "1시간 5분 12초"),
            ("아침 스트레칭", "07:05", "0시간 12분 45초")
        ],
        [
            ("영어 회화", "20:15", "0시간 35분 8초"),
            ("디자인 시안 정리", "15:40", "1시간 24분 16초"),
            ("점심 산책", "12:30", "0시간 22분 30초"),
            ("아침 러닝", "06:50", "0시간 48분 3초")
        ],
        [
            ("독서", "21:00", "0시간 50분 24초"),
            ("근력 운동", "17:20", "1시간 10분 5초"),
            ("프로젝트 작업", "10:30", "2시간 8분 40초"),
            ("아침 산책", "08:10", "0시간 28분 14초")
        ]
    ]
}
