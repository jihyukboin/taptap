import SwiftUI

struct HistoryView: View {
    @State private var searchText = ""
    @State private var days = HistoryRecord.sampleDays()

    var body: some View {
        NavigationStack {
            List {
                ForEach(days, id: \.date) { day in
                    let records = day.records.filter {
                        searchText.isEmpty || $0.title.localizedStandardContains(searchText)
                    }
                    if !records.isEmpty {
                        Section(day.date) {
                            ForEach(records, id: \.time) { record in
                                NavigationLink(value: record) {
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
            }
            .navigationDestination(for: HistoryRecord.self) { record in
                HistoryDetailView(record: record)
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
}

private struct HistoryDetailView: View {
    let record: HistoryRecord

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group {
                    #if os(iOS)
                    Text("\(record.date) · \(record.time) · \(record.duration)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    #else
                    Text("\(record.date)\n\(record.time) · \(record.duration)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    #endif

                    VoicePlayerView()
                    section(record.summary) {
                        Label("AI 요약", systemImage: "sparkles")
                            .foregroundStyle(.blue)
                    }
                }
                .padding(.horizontal)

                Divider()

                section(record.transcript) {
                    Text("전체 전사 내용")
                }
                .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom)
        }
        .navigationTitle(record.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
    }

    private func section(_ content: String, @ViewBuilder title: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            title()
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(content)
                .font(.body)
                .lineSpacing(4)
        }
    }
}
