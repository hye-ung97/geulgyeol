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
    var navBasics: String { t("기초 획 · 자모 · 알파벳", "Basics · Letterforms") }
    var navSentences: String { t("속담 · 명언 · 시구", "Proverbs · Quotes · Poetry") }
    var navLongform: String { t("긴 글 필사 · 시 · 산문", "Long-Form · Poetry & Prose") }
    var navCustom: String { t("내 문장 자유 연습", "Custom Sentence") }
    var navHistory: String { t("연습 기록 갤러리", "Practice Gallery") }
    var navFonts: String { t("글꼴 관리", "Font Library") }
    var navAbout: String { t("앱 정보", "About") }

    // 언어 토글
    var practiceKoreanLabel: String { t("한글 연습", "Korean (한글)") }
    var practiceEnglishLabel: String { "English" }
    var uiLanguageTitle: String { t("앱 표시 언어", "App Language") }

    // 홈 화면
    var coursesShort: String { t("코스 목록", "Courses") }
    var recordsShort: String { t("기록", "History") }
    var fontsShort: String { t("글꼴", "Fonts") }
    var addCustomPromptCTA: String { t("+ 내 문장 바로 연습", "+ Custom Prompt") }
    var homeGreeting: String { t("오늘도 차분하게 한 줄 써볼까요?", "Ready for a calm writing session?") }
    var basicsHeading: String { t("기초 획 · 자모 · 알파벳 집중 교정", "Basics & Letterform Drills") }
    var sentencesHeading: String { t("속담 · 명언 · 시구 필사", "Proverbs, Quotes & Poetry") }
    var todayBadge: String { t("오늘의 5분 필사", "Daily 5-Min Practice") }
    var startPracticeCTA: String { t("바로 연습 시작 →", "Start Practice →") }
    var browseSentencesCTA: String { t("다른 문장 보기", "Browse Prompts") }
    var focusCharsTitle: String { t("오늘의 핵심 글자", "Focus Letters") }
    var recommendedCourses: String { t("기초 · 추천 연습 코스", "Recommended Courses") }
    var recentSavedTitle: String { t("최근 저장한 내 연습", "Recent Saved Notes") }
    var compareBeforeAfterCTA: String { t("전/후 비교 보기 →", "Compare Progress →") }
    var emptySavedHome: String {
        t(
            "아직 저장된 연습 기록이 없습니다. 오늘 첫 연습을 마친 뒤 '기록 저장'을 눌러보세요!",
            "No saved notes yet. Finish a sheet and tap 'Save Note' to track your progress!"
        )
    }
    var myAddedSentences: String { t("내가 추가한 문장", "My Custom Prompts") }
    var pencilSettingsTitle: String { t("Apple Pencil 필기 설정", "Apple Pencil Settings") }
    var pencilSettingsSub: String { t("만년필 필압 · 각도 반영 지원", "Pressure & tilt fountain pen") }
    var palmRejectionToggle: String { t("손바닥 터치 무시", "Palm Rejection") }

    // 연습 화면
    var backToHome: String { t("홈으로", "Home") }
    var backShort: String { t("홈", "Home") }
    var editPromptShort: String { t("문장 편집", "Edit Text") }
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
    var finishSubCompact: String { t("기록을 저장하거나 바로 다음 문장으로 이어갈 수 있어요", "Save your note or jump to the next prompt") }
    var scrollToTop: String { t("맨 위로 ↑", "Top ↑") }
    var nextPrompt: String { t("다음 문장 연습 →", "Next Prompt →") }
    var pencilScrollHintKo: String { t("펜슬로 쓰고 손가락으로 위·아래 스크롤하세요", "Write with Pencil, scroll freely with one finger") }
    var englishFourLineLegend: String {
        t(
            "4선 영어 가이드 · 상단선 / x-height(점선) / 기준선(실선) / 하단선",
            "4-Line Guide · Ascender / x-height (dashed) / Baseline (solid) / Descender"
        )
    }

    // 펜 굵기 & 공통 버튼
    var strokeThin: String { t("가늘게", "Fine") }
    var strokeMedium: String { t("보통", "Medium") }
    var strokeThick: String { t("굵게", "Bold") }
    var close: String { t("닫기", "Close") }
    var cancel: String { t("취소", "Cancel") }
    var delete: String { t("삭제", "Delete") }
    var open: String { t("열기", "Open") }
    var selectArrow: String { t("선택 →", "Select →") }

    // 커스텀 문장 시트
    var customSheetTitle: String { t("연습할 문장 고르기 · 직접 입력", "Choose or Write a Prompt") }
    var customSheetSub: String {
        t(
            "좋아하는 책 구절, 내 이름, 명언을 입력하면 바로 연습지로 바뀝니다",
            "Type a quote, name, or sentence to turn it into an instant practice sheet"
        )
    }
    var customInputLabel: String { t("연습 문장 입력 (최대 60자 권장)", "Practice Text (up to 60 chars recommended)") }
    var customFocusTitle: String { t("1단계 칸 교정 글자 선택 (최대 5글자)", "Step 1 Focus Letters (up to 5)") }
    var customFocusHint: String { t("탭해서 원하는 글자만 골라보세요", "Tap to toggle focus letters") }
    var customAutoSaveHint: String {
        t(
            "입력한 문장은 기기에 자동 저장되어 언제든 다시 연습할 수 있습니다",
            "Saved locally on your iPad so you can practice again anytime"
        )
    }
    var applyCustomCTA: String { t("이 문장으로 연습하기", "Practice This Text") }

    // 글꼴 관리 시트
    var fontSheetTitle: String { t("연습 글꼴 관리", "Handwriting Font Library") }
    var fontSheetSub: String {
        t(
            "무료 한글·영어 손글씨 폰트를 고르거나 보유한 .ttf / .otf 파일을 추가하세요",
            "Pick from free OFL handwriting fonts or import your own .ttf / .otf files"
        )
    }
    var importFontCTA: String { t("+ 내 폰트 불러오기", "+ Import Font") }
    var previewLabel: String { t("미리보기 문장:", "Preview:") }
    var liveApplyBadge: String { t("실시간 적용", "Live Preview") }
    var bundledFontSectionTitle: String { t("기본 제공 무료 폰트", "Bundled Free Fonts") }
    var oflLicenseTag: String { t("OFL 1.1 상업적 무료", "SIL OFL 1.1 Free") }
    var customFontSectionTitle: String { t("내가 추가한 폰트", "Imported Custom Fonts") }
    var emptyCustomFonts: String {
        t(
            "아직 추가한 폰트가 없습니다. 상단 '+ 내 폰트 불러오기'로 .ttf / .otf 파일을 추가할 수 있습니다.",
            "No custom fonts yet. Tap '+ Import Font' above to load .ttf or .otf files."
        )
    }
    var localSavedTag: String { t("로컬 저장", "Saved Locally") }
    var inUseBadge: String { t("사용 중", "Active") }
    var applyBadge: String { t("적용", "Use") }
    var selectedBadge: String { t("선택됨", "Selected") }

    // 기록 갤러리
    var galleryTitle: String { t("연습 기록 & 내 글씨 변화", "Practice Gallery & Progress") }
    var gallerySub: String { t("저장한 연습 노트를 나란히 놓고 글씨 변화를 확인해 보세요", "Compare your saved sheets side by side over time") }
    var galleryPortraitTitle: String { t("연습 기록 & 전/후 비교", "Practice Gallery") }
    var emptyGalleryTitle: String { t("아직 저장된 연습 기록이 없습니다", "No Saved Practice Notes Yet") }
    var emptyGallerySub: String {
        t(
            "연습 화면 우측 상단의 '기록 저장' 버튼을 누르면 여기에 차곡차곡 쌓여 전/후 비교를 할 수 있어요.",
            "Tap 'Save Note' on the practice sheet to build your before-and-after archive."
        )
    }
    var compareBadge: String { t("전 / 후 비교", "Before / After") }
    var compareHeading: String { t("첫 기록 vs 최신 기록", "First Note vs Latest Note") }
    var firstRecordLabel: String { t("첫 기록", "First") }
    var latestRecordLabel: String { t("최신 기록", "Latest") }
    var allRecordsTitle: String { t("전체 저장 기록", "All Saved Notes") }
    var saveToPhotosCTA: String { t("사진 앱에 저장", "Save to Photos") }
    var savedToPhotosMsg: String { t("사진 앱에 저장되었습니다", "Saved to Photos") }

    // 동적 문자열 헬퍼
    func fontCountBadge(_ count: Int) -> String {
        t("총 \(count)개 보유", "\(count) fonts")
    }

    func streakAndFontSubtitle(streakDays: Int, fontName: String) -> String {
        let streak = streakDays > 0 ? t("\(streakDays)일 연습 기록 · ", "\(streakDays)-day streak · ") : ""
        return streak + t("현재 폰트: \(fontName)", "Current font: \(fontName)")
    }

    func fontAppliedLabel(_ fontName: String) -> String {
        t("\(fontName) 적용", "Font: \(fontName)")
    }

    func heroMetaLine(practiceLanguage: PracticeLanguage, fontSize: Int) -> String {
        if practiceLanguage == .english {
            return t(
                "4선 알파벳 교정 + 영어 줄노트 · 글씨 크기 \(fontSize)pt",
                "4-line letter drill + ruled lines · \(fontSize)pt"
            )
        } else {
            return t(
                "칸 교정 5글자 + 문장 줄노트 · 글씨 크기 \(fontSize)pt",
                "5-char grid drill + lined sheet · \(fontSize)pt"
            )
        }
    }

    func sheetTitle(for mode: PaperLayoutMode, practiceLanguage: PracticeLanguage) -> String {
        switch (mode, practiceLanguage) {
        case (.hybrid, .korean): return t("오늘의 글씨 노트", "Daily Korean Note")
        case (.hybrid, .english): return t("오늘의 영어 4선 노트", "Daily 4-Line English Note")
        case (.gridOnly, .korean): return t("원고지 칸 집중 교정", "Square Grid Letter Drill")
        case (.gridOnly, .english): return t("알파벳 4선 집중 교정", "4-Line Alphabet Drill")
        case (.linedOnly, .korean): return t("줄노트 문장 실전 연습", "Ruled Sentence Practice")
        case (.linedOnly, .english): return t("4선 줄노트 영어 필사", "4-Line Ruled English Sheet")
        case (.blank, _): return t("자유 연습지", "Blank Practice Sheet")
        }
    }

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

    func contentKindName(_ kind: PracticeContentKind) -> String {
        switch kind {
        case .proverb: return t("속담", "Proverbs")
        case .quote: return t("명언", "Quotes")
        case .poetry: return t("시구", "Poetry")
        }
    }

    func categoryName(_ category: PracticeCategory, practiceLanguage: PracticeLanguage) -> String {
        switch (category, practiceLanguage) {
        case (.basics, .korean): return t("기초 획 · 자모", "Hangul Basics")
        case (.basics, .english): return t("기초 알파벳", "Alphabet Basics")
        case (.batchim, .korean): return t("받침 균형", "Batchim Balance")
        case (.batchim, .english): return t("다이어리 · 실전", "Journal Words")
        case (.sentences, _): return t("속담 · 명언 · 시구", "Proverbs · Quotes · Poetry")
        case (.custom, _): return t("직접 입력", "Custom")
        }
    }

    func itemBadgeLabel(_ item: PracticeItem) -> String {
        if let kind = item.source?.kind {
            return contentKindName(kind)
        }
        return categoryName(item.category, practiceLanguage: item.language)
    }
}
