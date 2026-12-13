import Foundation

/// 앱 전체 한국어 / 영어 UI 다국어 문자열 헬퍼 (시스템 언어 자동 감지 + 앱 내 전환 지원)
struct L10n {
    let isEnglish: Bool

    init(isEnglish: Bool) {
        self.isEnglish = isEnglish
    }

    func t(_ ko: String, _ en: String) -> String {
        isEnglish ? en : ko
    }

    // 브랜드
    var appName: String { t("글결", "Geulgyeol") }
    var appTagline: String { t("내 글씨의 결을 다듬는 노트", "Daily Handwriting Journal") }

    // 내비게이션
    var navHome: String { t("홈 · 오늘의 필사", "Home · Daily Practice") }
    var navBasics: String { t("기초 획 · 알파벳", "Basics · Letterforms") }
    var navSentences: String { t("짧은 문장 · 시구", "Sentences · Quotes") }
    var navCustom: String { t("내 문장 자유 연습", "Custom Sentence") }
    var navHistory: String { t("연습 기록 갤러리", "Practice Gallery") }
    var navFonts: String { t("글꼴 관리", "Font Library") }

    // 언어 토글
    var practiceKoreanLabel: String { t("한글 연습", "Korean (한글)") }
    var practiceEnglishLabel: String { "English" }

    // 연습 화면
    var backToHome: String { t("홈으로", "Home") }
    var backShort: String { t("홈", "Home") }
    var changeSentenceHint: String { t("다른 문장 · 직접 입력", "Custom sentence") }
    var changeSentenceCTA: String { t("바꾸기 →", "Edit →") }
    var fontSize: String { t("글씨 크기", "Font Size") }
    var fontSizeShort: String { t("크기", "Size") }
    var guideOpacity: String { t("가이드 투명도", "Guide Opacity") }
    var guideOpacityShort: String { t("투명도", "Opacity") }
    var paperLayout: String { t("연습지 구성", "Paper Layout") }
    var guideFlow: String { t("가이드 흐름", "Guide Flow") }
    var practiceFont: String { t("연습 글꼴", "Handwriting Font") }
    var changeFont: String { t("변경 ▾", "Change ▾") }
    var moreAndImport: String { t("+ 더보기 · 추가", "+ More · Import") }
    var overlayOn: String { t("겹쳐보기 켜짐", "Overlay On") }
    var overlayOff: String { t("원본 겹쳐보기", "Overlay Guide") }
    var clearCanvas: String { t("다시 쓰기", "Clear") }
    var saveRecord: String { t("기록 저장", "Save Note") }
    var saveShort: String { t("저장", "Save") }
    var undo: String { t("실행취소", "Undo") }
    var pencilOnly: String { t("펜슬 전용", "Pencil Only") }
    var pencilAndTouch: String { t("펜슬+터치", "Pencil+Touch") }
    var savedToast: String { t("연습 기록에 저장되었습니다", "Saved to Practice Gallery") }
    var finishTitle: String { t("이 문장 연습을 마치셨나요?", "Finished this prompt?") }
    var finishSub: String { t("지금 쓴 노트를 기록에 남기거나 바로 다음 문장으로 이어갈 수 있어요", "Save your progress or continue to the next prompt") }
    var scrollToTop: String { t("맨 위로 ↑", "Top ↑") }
    var nextPrompt: String { t("다음 문장 연습 →", "Next Prompt →") }

    // 용지 모드 (언어별 자연스러운 이름)
    func paperModeName(_ mode: PaperLayoutMode, practiceLanguage: PracticeLanguage) -> String {
        switch (mode, practiceLanguage) {
        case (.hybrid, .korean): return t("칸 + 문장", "Grid + Lines")
        case (.hybrid, .english): return t("알파벳 + 문장", "Letters + Lines")
        case (.gridOnly, .korean): return t("원고지 칸만", "Square Grid")
        case (.gridOnly, .english): return t("알파벳 집중", "Letter Grid")
        case (.linedOnly, .korean): return t("줄노트만", "Ruled Lines")
        case (.linedOnly, .english): return t("4선 줄노트", "4-Line Ruled")
        case (.blank, _): return t("빈 연습지", "Blank Sheet")
        }
    }

    func guideFlowName(_ flow: GuideFlowMode) -> String {
        switch flow {
        case .progressiveFade: return t("점점 흐리게", "Fade Out")
        case .uniform: return t("전체 동일", "Uniform")
        }
    }

    func penToolName(_ tool: PenToolType) -> String {
        switch tool {
        case .fountainPen: return t("만년필", "Fountain")
        case .ballpoint: return t("볼펜", "Monoline")
        case .pencil: return t("연필", "Pencil")
        case .eraser: return t("지우개", "Eraser")
        }
    }

    func categoryName(_ category: PracticeCategory, practiceLanguage: PracticeLanguage) -> String {
        switch (category, practiceLanguage) {
        case (.basics, .korean): return t("기초 획 · 자모", "Hangul Basics")
        case (.basics, .english): return t("기초 알파벳", "Alphabet Basics")
        case (.batchim, .korean): return t("받침 균형", "Batchim Balance")
        case (.batchim, .english): return t("다이어리 · 실전", "Journal Words")
        case (.sentences, _): return t("실전 문장 · 필사", "Sentences & Quotes")
        case (.custom, _): return t("직접 입력", "Custom")
        }
    }
}
