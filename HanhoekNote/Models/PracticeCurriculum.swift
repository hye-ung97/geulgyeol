import Foundation

/// 한국어 & 영어 저작권 안전 커리큘럼
enum PracticeCurriculum {
    // MARK: - Korean
    static let dailyFeaturedKorean = PracticeItem(
        id: "daily-1",
        title: "오늘의 5분 필사",
        text: "천천히 쓴 글씨에는 그날의 마음이 남는다.",
        focusCharacters: ["마", "음", "글", "씨", "남"],
        category: .sentences,
        subtitle: "낱글자 균형을 잡은 뒤 문장으로 이어 써보세요",
        recommendedPaper: .hybrid,
        language: .korean
    )

    static let dailyFeatured = dailyFeaturedKorean

    static let basicsKorean: [PracticeItem] = [
        PracticeItem(
            id: "basic-1",
            title: "직각 자음 ㄱ ㄴ ㄷ ㄹ ㅁ",
            text: "가나다라마 나비 도토리 마음 모자",
            focusCharacters: ["가", "나", "다", "라", "마"],
            category: .basics,
            subtitle: "가로획과 세로획의 직각 균형 잡기",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "basic-2",
            title: "사선 자음 ㅅ ㅈ ㅊ",
            text: "사람 시계 자주 차분 초록 시간",
            focusCharacters: ["사", "람", "자", "차", "초"],
            category: .basics,
            subtitle: "사선 각도와 대칭 균형 익히기",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "basic-3",
            title: "원형 · 대칭 자음 ㅇ ㅎ ㅂ ㅍ",
            text: "아이 하늘 바람 포도 커피 토끼",
            focusCharacters: ["아", "하", "바", "포", "토"],
            category: .basics,
            subtitle: "동그라미와 좌우 균형 안정화",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "basic-4",
            title: "모음 균형 ㅏ ㅓ ㅗ ㅜ ㅡ ㅣ",
            text: "아침 저녁 오늘 우주 흐림 이슬",
            focusCharacters: ["아", "저", "오", "우", "이"],
            category: .basics,
            subtitle: "세로 모음과 가로 모음의 길이 비율",
            recommendedPaper: .gridOnly,
            language: .korean
        )
    ]

    static let batchimKorean: [PracticeItem] = [
        PracticeItem(
            id: "batchim-1",
            title: "안정적인 받침 ㅁ · ㅂ · ㅇ",
            text: "봄 밤 마음 바람 사랑 별빛 평온 행복",
            focusCharacters: ["봄", "밤", "마", "음", "별"],
            category: .batchim,
            subtitle: "받침이 붙어도 글자가 커지지 않게 조절",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "batchim-2",
            title: "어려운 ㄹ 받침 집중 교정",
            text: "하늘 가을 겨울 글씨 달빛 물결 오늘 내일",
            focusCharacters: ["늘", "을", "글", "달", "물"],
            category: .batchim,
            subtitle: "ㄹ 받침이 넓어지거나 찌그러지지 않게 연습",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "batchim-3",
            title: "수평 · 각도 받침 ㄴ · ㄱ · ㅅ",
            text: "순간 기억 약속 햇살 계절 시간 따뜻",
            focusCharacters: ["순", "간", "약", "햇", "살"],
            category: .batchim,
            subtitle: "받침 기준선을 일직선으로 맞추기",
            recommendedPaper: .gridOnly,
            language: .korean
        ),
        PracticeItem(
            id: "batchim-4",
            title: "겹받침 균형 잡기",
            text: "맑은 하늘 밝은 마음 넓은 세상 읽는 삶",
            focusCharacters: ["맑", "밝", "넓", "읽", "삶"],
            category: .batchim,
            subtitle: "복잡한 겹받침도 칸 안에 단정하게 담기",
            recommendedPaper: .gridOnly,
            language: .korean
        )
    ]

    static let sentencesKorean: [PracticeItem] = [
        dailyFeaturedKorean,
        PracticeItem(
            id: "sent-pangram-1",
            title: "한글 14자음 점검 (전/후 비교 추천)",
            text: "다람쥐 헌 쳇바퀴에 타고파.",
            focusCharacters: ["람", "쥐", "쳇", "퀴", "파"],
            category: .sentences,
            subtitle: "한글의 모든 자음을 한 문장으로 점검하는 대표 팬그램",
            recommendedPaper: .hybrid,
            language: .korean
        ),
        PracticeItem(
            id: "sent-2",
            title: "단정한 하루의 속도",
            text: "오늘도 내 속도로 단정하게 한 줄을 채워본다.",
            focusCharacters: ["늘", "속", "단", "정", "줄"],
            category: .sentences,
            subtitle: "굿노트 필기처럼 일정한 크기와 기준선 유지",
            recommendedPaper: .linedOnly,
            language: .korean
        ),
        PracticeItem(
            id: "sent-3",
            title: "한 획씩 또박또박",
            text: "서두르지 않아도 괜찮아, 한 획씩 또박또박.",
            focusCharacters: ["괜", "찮", "획", "또", "박"],
            category: .sentences,
            subtitle: "속도를 줄이고 획 끝 힘을 정돈하는 연습",
            recommendedPaper: .hybrid,
            language: .korean
        ),
        PracticeItem(
            id: "sent-4",
            title: "봄바람의 자리",
            text: "봄바람이 머무는 자리에 작은 꽃이 핀다.",
            focusCharacters: ["봄", "바", "람", "꽃", "핀"],
            category: .sentences,
            subtitle: "받침과 겹자음이 고르게 섞인 필사 문장",
            recommendedPaper: .hybrid,
            language: .korean
        ),
        PracticeItem(
            id: "sent-5",
            title: "생각을 가지런히",
            text: "글씨를 바르게 쓰면 생각도 가지런해진다.",
            focusCharacters: ["글", "씨", "바", "생", "각"],
            category: .sentences,
            subtitle: "자간과 글자 높낮이를 일정하게 맞추기",
            recommendedPaper: .linedOnly,
            language: .korean
        ),
        PracticeItem(
            id: "sent-8",
            title: "굿노트 다이어리 날짜 · 할 일",
            text: "2026년 12월 13일 일요일 · 오늘의 할 일",
            focusCharacters: ["년", "월", "일", "요", "할"],
            category: .sentences,
            subtitle: "다이어리에서 가장 자주 쓰는 숫자와 날짜 조합",
            recommendedPaper: .linedOnly,
            language: .korean
        ),
        PracticeItem(
            id: "sent-9",
            title: "독서 메모 헤더",
            text: "독서 메모 · 기억하고 싶은 문장과 나의 생각",
            focusCharacters: ["독", "서", "기", "억", "문"],
            category: .sentences,
            subtitle: "굿노트 공부 · 독서 필기 실전 표현",
            recommendedPaper: .linedOnly,
            language: .korean
        )
    ]

    // MARK: - English
    static let dailyFeaturedEnglish = PracticeItem(
        id: "en-daily-1",
        title: "Daily 5-Min Practice",
        text: "Write slowly, think clearly.",
        focusCharacters: ["Ww", "Ss", "Gg", "Yy"],
        category: .sentences,
        subtitle: "Match ascender, x-height, and baseline on 4-line guides",
        recommendedPaper: .hybrid,
        language: .english
    )

    static let basicsEnglish: [PracticeItem] = [
        PracticeItem(
            id: "en-basic-1",
            title: "Alphabet A – F",
            text: "Aa Bb Cc Dd Ee Ff",
            focusCharacters: ["Aa", "Bb", "Cc", "Dd"],
            category: .basics,
            subtitle: "Tall ascenders & balanced round curves",
            recommendedPaper: .gridOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-basic-2",
            title: "Alphabet G – M",
            text: "Gg Hh Ii Jj Kk Ll Mm",
            focusCharacters: ["Gg", "Hh", "Jj", "Mm"],
            category: .basics,
            subtitle: "Descender loops & even stem spacing",
            recommendedPaper: .gridOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-basic-3",
            title: "Alphabet N – T",
            text: "Nn Oo Pp Qq Rr Ss Tt",
            focusCharacters: ["Pp", "Qq", "Rr", "Ss"],
            category: .basics,
            subtitle: "Smooth curves and crisp crossbars",
            recommendedPaper: .gridOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-basic-4",
            title: "Alphabet U – Z",
            text: "Uu Vv Ww Xx Yy Zz",
            focusCharacters: ["Ww", "Xx", "Yy", "Zz"],
            category: .basics,
            subtitle: "Diagonal angles and tail rhythm",
            recommendedPaper: .gridOnly,
            language: .english
        )
    ]

    static let journalEnglish: [PracticeItem] = [
        PracticeItem(
            id: "en-journal-1",
            title: "Days of the Week",
            text: "Monday Tuesday Wednesday Thursday Friday",
            focusCharacters: ["Mm", "Tt", "Ww", "Ff"],
            category: .batchim,
            subtitle: "Essential planner & GoodNotes headers",
            recommendedPaper: .linedOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-journal-2",
            title: "Months & Dates",
            text: "January April October December 13, 2026",
            focusCharacters: ["Jj", "Aa", "Oo", "Dd"],
            category: .batchim,
            subtitle: "Clean monthly diary headings & numbers",
            recommendedPaper: .linedOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-journal-3",
            title: "Daily Study Headers",
            text: "Daily Journal · To-Do List · Reading Notes",
            focusCharacters: ["Dd", "Jj", "Tt", "Rr"],
            category: .batchim,
            subtitle: "Practical GoodNotes section titles",
            recommendedPaper: .linedOnly,
            language: .english
        )
    ]

    static let sentencesEnglish: [PracticeItem] = [
        dailyFeaturedEnglish,
        PracticeItem(
            id: "en-sent-pangram",
            title: "A–Z Pangram Check",
            text: "The quick brown fox jumps over the lazy dog.",
            focusCharacters: ["Qq", "Ff", "Gg", "Zz"],
            category: .sentences,
            subtitle: "Practice every English letter in one sentence",
            recommendedPaper: .linedOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-sent-2",
            title: "One Stroke at a Time",
            text: "Good things take time, one stroke at a time.",
            focusCharacters: ["Gg", "Tt", "Kk", "Ss"],
            category: .sentences,
            subtitle: "Steady x-height and relaxed spacing",
            recommendedPaper: .linedOnly,
            language: .english
        ),
        PracticeItem(
            id: "en-sent-3",
            title: "Small Daily Steps",
            text: "Small daily steps create lasting change.",
            focusCharacters: ["Ss", "Dd", "Pp", "Gg"],
            category: .sentences,
            subtitle: "Smooth cursive or print flow",
            recommendedPaper: .hybrid,
            language: .english
        ),
        PracticeItem(
            id: "en-sent-4",
            title: "Quiet Pages",
            text: "Quiet pages bring a calm and steady mind.",
            focusCharacters: ["Qq", "Pp", "Gg", "Mm"],
            category: .sentences,
            subtitle: "Balanced ascenders and descenders",
            recommendedPaper: .hybrid,
            language: .english
        )
    ]

    // MARK: - Language-filtered accessors
    static func featured(for lang: PracticeLanguage) -> PracticeItem {
        lang == .english ? dailyFeaturedEnglish : dailyFeaturedKorean
    }

    static func basicsItems(for lang: PracticeLanguage) -> [PracticeItem] {
        lang == .english ? basicsEnglish : basicsKorean
    }

    static func secondaryItems(for lang: PracticeLanguage) -> [PracticeItem] {
        lang == .english ? journalEnglish : batchimKorean
    }

    static func sentenceItems(for lang: PracticeLanguage) -> [PracticeItem] {
        lang == .english ? sentencesEnglish : sentencesKorean
    }

    // Legacy aliases for compatibility
    static var basicsItems: [PracticeItem] { basicsKorean }
    static var batchimItems: [PracticeItem] { batchimKorean }
    static var sentenceItems: [PracticeItem] { sentencesKorean }
}
