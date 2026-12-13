import Foundation

/// 한국어 & 영어 저작권 안전 커리큘럼 (전승 속담 · 고전 명언 · 만료저작물 시구 · 기초 교정)
enum PracticeCurriculum {
    // MARK: - Korean Featured
    static let dailyFeaturedKorean = PracticeItem(
        id: "poetry-1",
        title: "서시 · 오늘의 5분 필사",
        text: "오늘 밤에도 별이 바람에 스치운다.",
        focusCharacters: ["늘", "밤", "별", "람", "운"],
        category: .sentences,
        subtitle: "친숙한 어휘와 다양한 받침을 차분하게 연습해 보세요",
        recommendedPaper: .hybrid,
        language: .korean,
        source: PracticeSource(
            kind: .poetry,
            attribution: "윤동주, 「서시」",
            urlString: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000779"
        )
    )

    static let dailyFeatured = dailyFeaturedKorean

    // MARK: - Korean Basics & Batchim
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

    // MARK: - Korean Proverbs, Quotes, Poetry
    static let proverbItemsKorean: [PracticeItem] = [
        PracticeItem(
            id: "proverb-1",
            title: "가볍게 여는 첫 문장",
            text: "시작이 반이다.",
            focusCharacters: ["시", "작", "반", "이", "다"],
            category: .sentences,
            subtitle: "받침 없는 글자와 받침 글자 대비 연습",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://krdict.korean.go.kr/kor/dicSearch/SearchView?ParaWordNo=36687")
        ),
        PracticeItem(
            id: "proverb-2",
            title: "꾸준함의 첫 걸음",
            text: "천 리 길도 한 걸음부터.",
            focusCharacters: ["천", "길", "걸", "음", "터"],
            category: .sentences,
            subtitle: "ㄴ·ㄹ·ㅁ 받침과 띄어쓰기 간격을 고르게 연습",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://www.korean.go.kr/nkview/nklife/1994_2/4_2.html")
        ),
        PracticeItem(
            id: "proverb-3",
            title: "작은 습관의 힘",
            text: "티끌 모아 태산.",
            focusCharacters: ["티", "끌", "모", "태", "산"],
            category: .sentences,
            subtitle: "된소리 ㄲ과 세로·가로 모음 크기 비교",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://www.korean.go.kr/nkview/nklife/1994_2/4_2.html")
        ),
        PracticeItem(
            id: "proverb-4",
            title: "함께하는 마음",
            text: "백지장도 맞들면 낫다.",
            focusCharacters: ["백", "장", "맞", "들", "낫"],
            category: .sentences,
            subtitle: "ㄱ·ㅇ·ㅈ·ㄹ·ㅅ 받침을 한 문장에서 비교",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://krdict.korean.go.kr/eng/dicSearch/SearchView?ParaWordNo=58697")
        ),
        PracticeItem(
            id: "proverb-5",
            title: "다정한 말의 울림",
            text: "가는 말이 고와야 오는 말이 곱다.",
            focusCharacters: ["가", "말", "와", "오", "곱"],
            category: .sentences,
            subtitle: "반복되는 '말이'를 같은 크기로 쓰고 ㅘ 모음 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://krdict.korean.go.kr/kor/dicSearch/SearchView?ParaWordNo=27500")
        ),
        PracticeItem(
            id: "proverb-6",
            title: "실천으로 완성하기",
            text: "구슬이 서 말이라도 꿰어야 보배.",
            focusCharacters: ["구", "슬", "말", "꿰", "배"],
            category: .sentences,
            subtitle: "ㄲ과 복합 모음 ㅞ를 포함한 중급 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://world.kbs.co.kr/service/contents_view.htm?board_seq=229053&id=&lang=k&menu_cate=learnkorean&page=248")
        ),
        PracticeItem(
            id: "proverb-7",
            title: "차분한 확인",
            text: "돌다리도 두들겨 보고 건너라.",
            focusCharacters: ["돌", "두", "들", "겨", "건"],
            category: .sentences,
            subtitle: "ㄹ의 위치 변화와 ㄷ·ㄹ 반복을 차분하게 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .proverb, attribution: "우리나라 속담", urlString: "https://krdict.korean.go.kr/eng/dicSearch/SearchView?ParaWordNo=48229")
        )
    ]

    static let quoteItemsKorean: [PracticeItem] = [
        // 고전 명언: 원문(공유 저작물)에서 글결이 직접 옮긴 번역. 원문 · 출처는 docs/content-sources.md
        PracticeItem(
            id: "quote-1",
            title: "배움과 익힘의 기쁨",
            text: "배우고 때맞춰 익히면 이 또한 기쁘지 않은가.",
            focusCharacters: ["배", "때", "익", "쁘", "않"],
            category: .sentences,
            subtitle: "반복 음절 '때'와 겹받침 '않' 균형 연습",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .quote, attribution: "공자, 『논어』 학이 1", urlString: "https://ctext.org/analects/xue-er")
        ),
        PracticeItem(
            id: "quote-2",
            title: "덕과 이웃",
            text: "덕 있는 사람은 외롭지 않다. 반드시 이웃이 있다.",
            focusCharacters: ["덕", "외", "롭", "않", "웃"],
            category: .sentences,
            subtitle: "복합 모음과 겹받침, 마침표 뒤 여백 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .quote, attribution: "공자, 『논어』 이인 25", urlString: "https://ctext.org/analects/li-ren")
        ),
        PracticeItem(
            id: "quote-3",
            title: "작은 데서 시작되는 큰일",
            text: "천하의 큰일은 반드시 작고 세세한 데서 시작된다.",
            focusCharacters: ["세", "큰", "반", "작", "된"],
            category: .sentences,
            subtitle: "문장 전체의 글자 크기를 고르게 유지하기",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .quote, attribution: "노자, 『도덕경』 63장", urlString: "https://ctext.org/dao-de-jing")
        ),
        PracticeItem(
            id: "quote-4",
            title: "만족을 아는 사람",
            text: "만족을 아는 사람이 곧 부유한 사람이다.",
            focusCharacters: ["만", "족", "곧", "람", "유"],
            category: .sentences,
            subtitle: "초급 줄노트에서 기준선을 일정하게 맞추기",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .quote, attribution: "노자, 『도덕경』 33장", urlString: "https://ctext.org/dao-de-jing")
        ),
        PracticeItem(
            id: "quote-5",
            title: "마음의 평화",
            text: "평화를 가져다줄 수 있는 것은 오직 자기 자신뿐이다.",
            focusCharacters: ["평", "화", "줄", "신", "뿐"],
            category: .sentences,
            subtitle: "복합 모음 ㅘ와 된소리 ㅃ, ㄹ 받침 함께 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .quote, attribution: "랠프 월도 에머슨, 「자기 신뢰」(1841)", urlString: "https://archive.vcu.edu/english/engweb/transcendentalism/authors/emerson/essays/selfreliance.html")
        )
    ]

    static let poetryItemsKorean: [PracticeItem] = [
        dailyFeaturedKorean,
        PracticeItem(
            id: "poetry-2",
            title: "새로운 길",
            text: "나의 길은 언제나 새로운 길\n오늘도…… 내일도……",
            focusCharacters: ["길", "언", "새", "늘", "일"],
            category: .sentences,
            subtitle: "두 줄의 길이 차이와 반복되는 '길' 활용 필사",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .poetry, attribution: "윤동주, 「새로운 길」", urlString: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000777")
        ),
        PracticeItem(
            id: "poetry-3",
            title: "청포도",
            text: "내 고장 칠월은\n청포도가 익어가는 시절",
            focusCharacters: ["장", "칠", "월", "청", "익"],
            category: .sentences,
            subtitle: "ㅊ·ㅍ 계열 자음과 받침을 고르게 연습",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .poetry, attribution: "이육사, 「청포도」", urlString: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9001047")
        ),
        PracticeItem(
            id: "poetry-4",
            title: "돌담에 속삭이는 햇발",
            text: "돌담에 속삭이는 햇발같이\n풀 아래 웃음짓는 샘물같이",
            focusCharacters: ["돌", "속", "햇", "웃", "샘"],
            category: .sentences,
            subtitle: "'같이'의 반복과 두 줄의 시각적 균형 연습",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .poetry, attribution: "김영랑, 「돌담에 속삭이는 햇발」", urlString: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000347")
        ),
        PracticeItem(
            id: "poetry-5",
            title: "산유화",
            text: "산에는 꽃피네\n꽃이 피네\n갈 봄 여름 없이\n꽃이 피네",
            focusCharacters: ["꽃", "피", "갈", "봄", "없"],
            category: .sentences,
            subtitle: "같은 글자를 반복하며 크기 일관성 점검",
            recommendedPaper: .linedOnly,
            language: .korean,
            source: PracticeSource(kind: .poetry, attribution: "김소월, 「산유화」", urlString: "https://encykorea.aks.ac.kr/Article/E0026311")
        ),
        PracticeItem(
            id: "poetry-6",
            title: "향수",
            text: "그곳이 차마 꿈엔들 잊힐 리야",
            focusCharacters: ["곳", "꿈", "엔", "잊", "힐"],
            category: .sentences,
            subtitle: "된소리 ㄲ과 복잡한 받침을 단정하게 필사",
            recommendedPaper: .hybrid,
            language: .korean,
            source: PracticeSource(kind: .poetry, attribution: "정지용, 「향수」", urlString: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9029774")
        )
    ]

    static var sentencesKorean: [PracticeItem] {
        proverbItemsKorean + quoteItemsKorean + poetryItemsKorean
    }

    // MARK: - English Featured
    static let dailyFeaturedEnglish = PracticeItem(
        id: "en-daily-1",
        title: "Daily 5-Min Practice",
        text: "Write slowly, think clearly.",
        focusCharacters: ["Ww", "Ss", "Gg", "Yy"],
        category: .sentences,
        subtitle: "Match ascender, x-height, and baseline on 4-line guides",
        recommendedPaper: .hybrid,
        language: .english,
        source: PracticeSource(kind: .proverb, attribution: "Daily Handwriting Practice", urlString: nil)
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

    static let proverbItemsEnglish: [PracticeItem] = [
        dailyFeaturedEnglish,
        PracticeItem(
            id: "en-sent-pangram",
            title: "A–Z Pangram Check",
            text: "The quick brown fox jumps over the lazy dog.",
            focusCharacters: ["Qq", "Ff", "Gg", "Zz"],
            category: .sentences,
            subtitle: "Practice every English letter in one classic sentence",
            recommendedPaper: .linedOnly,
            language: .english,
            source: PracticeSource(kind: .proverb, attribution: "Classic English Pangram", urlString: nil)
        ),
        PracticeItem(
            id: "en-prov-2",
            title: "Steady Progress",
            text: "Well begun is half done.",
            focusCharacters: ["Ww", "Bb", "Gg", "Dd"],
            category: .sentences,
            subtitle: "Short, crisp rhythm for clean x-height practice",
            recommendedPaper: .hybrid,
            language: .english,
            source: PracticeSource(kind: .proverb, attribution: "Traditional Proverb", urlString: nil)
        ),
        PracticeItem(
            id: "en-prov-3",
            title: "One Stroke at a Time",
            text: "Little strokes fell great oaks.",
            focusCharacters: ["Ll", "Ss", "Ff", "Gg"],
            category: .sentences,
            subtitle: "Tall ascenders and balanced spacing",
            recommendedPaper: .hybrid,
            language: .english,
            source: PracticeSource(kind: .proverb, attribution: "Traditional Proverb", urlString: nil)
        )
    ]

    static let quoteItemsEnglish: [PracticeItem] = [
        PracticeItem(
            id: "en-quote-1",
            title: "Inner Peace",
            text: "Nothing can bring you peace but yourself.",
            focusCharacters: ["Nn", "Pp", "Gg", "Yy"],
            category: .sentences,
            subtitle: "Smooth descenders and relaxed word spacing",
            recommendedPaper: .linedOnly,
            language: .english,
            source: PracticeSource(kind: .quote, attribution: "Ralph Waldo Emerson, Self-Reliance (1841)", urlString: "https://archive.vcu.edu/english/engweb/transcendentalism/authors/emerson/essays/selfreliance.html")
        ),
        PracticeItem(
            id: "en-quote-2",
            title: "Simplify",
            text: "Simplify, simplify.",
            focusCharacters: ["Ss", "Pp", "Ff", "Yy"],
            category: .sentences,
            subtitle: "Repeat one word with matching ascenders and descenders",
            recommendedPaper: .linedOnly,
            language: .english,
            source: PracticeSource(kind: .quote, attribution: "Henry David Thoreau, Walden (1854)", urlString: "https://www.gutenberg.org/ebooks/205")
        ),
        PracticeItem(
            id: "en-quote-3",
            title: "Small Daily Steps",
            text: "Small daily steps create lasting change.",
            focusCharacters: ["Ss", "Dd", "Pp", "Gg"],
            category: .sentences,
            subtitle: "Smooth cursive or print flow",
            recommendedPaper: .hybrid,
            language: .english,
            source: PracticeSource(kind: .quote, attribution: "Daily Writing Note", urlString: nil)
        )
    ]

    static let poetryItemsEnglish: [PracticeItem] = [
        PracticeItem(
            id: "en-poetry-1",
            title: "Hope is the thing with feathers",
            text: "Hope is the thing with feathers\nThat perches in the soul.",
            focusCharacters: ["Hh", "Ff", "Tt", "Pp"],
            category: .sentences,
            subtitle: "Two-line poetic flow with tall ascenders",
            recommendedPaper: .hybrid,
            language: .english,
            source: PracticeSource(kind: .poetry, attribution: "Emily Dickinson (Public Domain)", urlString: nil)
        ),
        PracticeItem(
            id: "en-poetry-2",
            title: "Daffodils",
            text: "I wandered lonely as a cloud\nThat floats on high o'er vales and hills.",
            focusCharacters: ["Ww", "Ll", "Ff", "Hh"],
            category: .sentences,
            subtitle: "Practice cursive loops and natural line rhythm",
            recommendedPaper: .linedOnly,
            language: .english,
            source: PracticeSource(kind: .poetry, attribution: "William Wordsworth (1807)", urlString: nil)
        )
    ]

    static var sentencesEnglish: [PracticeItem] {
        proverbItemsEnglish + quoteItemsEnglish + poetryItemsEnglish
    }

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

    static func proverbItems(for lang: PracticeLanguage) -> [PracticeItem] {
        lang == .english ? proverbItemsEnglish : proverbItemsKorean
    }

    // Legacy aliases for compatibility
    static var basicsItems: [PracticeItem] { basicsKorean }
    static var batchimItems: [PracticeItem] { batchimKorean }
    static var sentenceItems: [PracticeItem] { sentencesKorean }
    static var proverbItems: [PracticeItem] { proverbItemsKorean }
}
