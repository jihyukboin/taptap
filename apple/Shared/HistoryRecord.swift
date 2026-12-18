import Foundation

struct HistoryRecord: Hashable {
    let date: String
    let title: String
    let time: String
    let seconds: Int
    let summary: String
    let transcript: String
    var audioURL: URL? = nil

    var duration: String {
        var parts: [String] = []
        if seconds >= 3600 { parts.append("\(seconds / 3600)시간") }
        if seconds >= 60 { parts.append("\(seconds / 60 % 60)분") }
        parts.append("\(seconds % 60)초")
        return parts.joined(separator: " ")
    }
}

extension HistoryRecord {
    static func dateLabel(_ date: Date) -> String {
        date.formatted(.verbatim(
            "\(year: .padded(4))년 \(month: .twoDigits)월 \(day: .twoDigits)일",
            timeZone: .current, calendar: Calendar(identifier: .gregorian)
        ))
    }

    static func sampleDays() -> [(date: String, records: [HistoryRecord])] {
        let calendar = Calendar(identifier: .gregorian)
        let today = Date.now
        func dateLabel(_ daysAgo: Int) -> String {
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: today) ?? today
            return HistoryRecord.dateLabel(date)
        }

        let todayLabel = dateLabel(0)
        let yesterday = dateLabel(1)
        let twoDaysAgo = dateLabel(2)
        return [
            (todayLabel, [
                HistoryRecord(date: todayLabel, title: "저녁 산책", time: "19:30", seconds: 42 * 60 + 18,
                    summary: "강변을 따라 걷다가 새로 열린 데크길을 발견했다. 주말에는 해 질 무렵 다시 걸어 보기로 했다.",
                    transcript: """
                    오늘은 집 앞 사거리에서 왼쪽으로 꺾어서 강변으로 내려왔어요. 평소에는 다리 밑에서 바로 돌아가는데 오늘 보니까 공사하던 데크길이 열렸네요.

                    길 끝에 벤치가 두 개 있어요. 여기 앉으니까 맞은편 아파트 불빛이 물에 길게 비치네요. 사진을 찍으려고 했는데 벌써 너무 어두워졌어요.

                    주말에는 해 지기 삼십 분 전에 나와 봐야겠어요. 그때쯤이면 저 다리 뒤로 해가 넘어가는 걸 볼 수 있을 것 같아요.
                    """
                ),
                HistoryRecord(date: todayLabel, title: "프로젝트 작업", time: "14:10", seconds: 2 * 3600 + 15 * 60 + 32,
                    summary: "기록 목록에서 날짜와 시간을 빠르게 확인할 수 있도록 화면 구성을 정했다. 다음 작업은 워치에서 긴 제목의 줄 바꿈을 확인하는 것이다.",
                    transcript: """
                    어제 만들어 둔 화면을 같이 볼게요. 지금은 제목 옆에 날짜까지 들어가서 제목이 조금만 길어져도 끝부분이 잘려요. 같은 날에 녹음한 건 날짜를 한 번만 보여 주면 어떨까요?

                    네, 날짜별로 묶으면 좋겠어요. 대신 같은 제목으로 녹음한 게 여러 개 있을 수 있으니까 시작 시간은 꼭 남겨 주세요. 오전에 한 회의랑 오후에 이어서 한 회의를 구분해야 하거든요.

                    그럼 첫 줄에 제목을 쓰고 둘째 줄에는 시작 시간하고 녹음 길이를 넣을게요. 둘 사이는 점으로 구분하고요. 한 시간보다 짧은 건 분하고 초만 읽히게 하면 훨씬 간결할 것 같아요.

                    상세 화면은 요약을 먼저 읽고 그 아래에서 원문을 확인할 수 있게 하죠. 목록으로 돌아왔을 때는 방금 검색한 단어가 그대로 남아 있으면 좋겠어요.

                    오늘은 여기까지 반영할게요. 내일은 작은 워치에서도 제목이 잘 보이는지 긴 문장으로 한번 확인해 볼게요.
                    """
                ),
                HistoryRecord(date: todayLabel, title: "독서", time: "09:20", seconds: 1 * 3600 + 5 * 60 + 12,
                    summary: "두 번째 장을 읽고 주인공의 편지에 대한 해석을 독서 모임 질문으로 남겼다.",
                    transcript: """
                    오늘은 두 번째 장까지 읽었어요. 처음에는 주인공이 편지를 기다리는 줄 알았는데 다시 읽으니까 자기가 쓴 편지를 아직 못 보낸 거였어요.

                    첫 장에 우체통 앞을 그냥 지나치는 장면이 있었잖아요. 그게 이제야 이해가 되네요. 다음 모임에서 다른 사람들은 언제 눈치챘는지 물어봐야겠어요.
                    """
                ),
                HistoryRecord(date: todayLabel, title: "아침 스트레칭", time: "07:05", seconds: 12 * 60 + 45,
                    summary: "아침에 어깨와 등을 가볍게 풀었다. 내일은 책상 옆에 매트를 미리 펼쳐 두기로 했다.",
                    transcript: """
                    아침에 알람을 끄고 바로 매트를 펴 봤어요. 어깨부터 천천히 돌리고 팔을 앞으로 쭉 뻗으니까 등이 시원하네요.

                    매트를 꺼내려면 의자를 매번 옮겨야 해서 좀 번거로워요. 오늘 저녁에는 책상 옆을 비워 두고 자기 전에 미리 펼쳐 놔야겠어요.
                    """
                ),
            ]),
            (yesterday, [
                HistoryRecord(date: yesterday, title: "영어 회화", time: "20:15", seconds: 35 * 60 + 8,
                    summary: "카페에서 주문을 바꾸는 상황을 연습했다. 다음에는 메뉴를 보지 않고 대화를 이어 가기로 했다.",
                    transcript: """
                    오늘은 카페에서 주문하는 연습을 했어요. 처음에는 커피 한 잔만 시켰는데 중간에 우유를 바꿔 달라고 하니까 말이 바로 안 나오더라고요.

                    두 번째에는 주문을 처음부터 다시 말하지 않고 바꾸고 싶은 부분만 짧게 물어봤어요. 다음에는 메뉴판을 덮고 해 볼게요.
                    """
                ),
                HistoryRecord(date: yesterday, title: "디자인 시안 정리", time: "15:40", seconds: 1 * 3600 + 24 * 60 + 16,
                    summary: "두 가지 시안 중 큰 사진을 사용한 안을 골랐다. 모바일에서도 사진의 중심이 보이도록 조정할 예정이다.",
                    transcript: """
                    시안을 두 개 나란히 놓고 보니까 차이가 확실히 보이네요. 왼쪽은 설명이 먼저 들어오고 오른쪽은 사진이 먼저 보여요.

                    이번에는 사진이 중요한 페이지니까 오른쪽으로 가죠. 다만 휴대폰에서 보면 사진 양쪽이 잘리면서 사람이 사라져요. 그 부분만 다시 맞춰 주세요.
                    """
                ),
                HistoryRecord(date: yesterday, title: "점심 산책", time: "12:30", seconds: 22 * 60 + 30,
                    summary: "점심시간에 도서관을 지나 공원까지 걸었다. 다음 산책 때 반납할 책을 챙기기로 했다.",
                    transcript: """
                    밥 먹고 도서관 쪽으로 나왔어요. 공원까지 이어지는 골목에 작은 빵집이 하나 생겼네요. 점심시간이라 그런지 줄이 꽤 길어요.

                    돌아오는 길에 보니까 도서관 입구에 무인 반납함이 있었어요. 내일은 현관에 둔 책 두 권을 가방에 넣고 나와야겠네요.
                    """
                ),
                HistoryRecord(date: yesterday, title: "아침 러닝", time: "06:50", seconds: 48 * 60 + 3,
                    summary: "운동장을 천천히 달리고 마지막 한 바퀴는 걸었다. 다음에는 출발 시간을 앞당기기로 했다.",
                    transcript: """
                    오늘은 골목길 대신 학교 옆 운동장에 왔어요. 처음 두 바퀴는 천천히 뛰고 그다음부터는 음악에 맞춰서 달렸어요.

                    마지막 한 바퀴는 걸으면서 시간을 보니까 벌써 출근 준비할 시간이네요. 다음에는 십 분만 더 일찍 나와야겠어요.
                    """
                ),
            ]),
            (twoDaysAgo, [
                HistoryRecord(date: twoDaysAgo, title: "독서", time: "21:00", seconds: 50 * 60 + 24,
                    summary: "새 소설의 첫 장을 읽었다. 반복해서 등장하는 기차역 장면에 표시를 남겼다.",
                    transcript: """
                    오늘 새로 시작한 소설은 첫 문장부터 기차역이 나와요. 인물이 바뀌어도 계속 같은 역에서 이야기가 시작되는 게 재밌어요.

                    처음에는 같은 날인 줄 알았는데 벽에 붙어 있는 시간표가 조금씩 달라요. 나중에 다시 비교해 보려고 세 군데에 책갈피를 꽂아 뒀어요.
                    """
                ),
                HistoryRecord(date: twoDaysAgo, title: "근력 운동", time: "17:20", seconds: 1 * 3600 + 10 * 60 + 5,
                    summary: "하체 운동과 등 운동을 번갈아 진행했다. 다음 운동을 위해 기구 설정을 기록했다.",
                    transcript: """
                    오늘은 스쿼트부터 시작하려고 했는데 자리가 다 차 있어서 등 운동을 먼저 했어요. 두 번째 세트부터는 손잡이를 바꿔서 해 봤어요.

                    다음에 또 헷갈릴 수 있으니까 적어 둘게요. 의자는 세 번째 칸이었고 손잡이는 가운데 선에 맞췄어요. 마지막에는 가볍게 걷고 마무리했어요.
                    """
                ),
                HistoryRecord(date: twoDaysAgo, title: "프로젝트 작업", time: "10:30", seconds: 2 * 3600 + 8 * 60 + 40,
                    summary: "첫 화면에 필요한 기능을 정리하고 오늘, 기록, 설정 세 탭으로 나누기로 했다.",
                    transcript: """
                    일단 앱을 처음 열었을 때 뭘 가장 먼저 보고 싶은지부터 정해 볼까요? 저는 오늘 녹음한 걸 바로 다시 확인할 수 있으면 좋겠어요.

                    그럼 첫 번째 탭은 오늘로 하고 예전 녹음까지 전부 찾는 곳은 기록으로 따로 두죠. 설정까지 합치면 세 개네요.

                    우선 세 화면을 오갈 수 있게 만들어 놓고 다음 회의 때 기록 목록에 어떤 정보가 필요한지 정해 봅시다.
                    """
                ),
                HistoryRecord(date: twoDaysAgo, title: "아침 산책", time: "08:10", seconds: 28 * 60 + 14,
                    summary: "동네 시장을 한 바퀴 돌며 아침에 문을 여는 가게를 확인했다.",
                    transcript: """
                    오늘은 평소랑 반대 방향으로 걸어서 시장 입구까지 왔어요. 문을 연 가게가 별로 없을 줄 알았는데 벌써 떡집 앞에는 사람들이 있네요.

                    골목 안쪽에 있는 꽃집도 여덟 시부터 연다고 적혀 있어요. 다음에 아침에 꽃을 사야 할 때는 이쪽으로 오면 되겠어요.
                    """
                ),
            ]),
        ]
    }
}
