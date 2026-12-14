import SwiftUI

/// 앱 최상위 루트 컨테이너 (홈 / 긴 글 필사 서재 / 연습 / 기록 + 문장 입력·글꼴 관리 시트)
struct RootView: View {
    @StateObject private var fontManager = FontManager()
    @StateObject private var store = PracticeStore()
    @StateObject private var longformStore = LongformStore()

    @State private var activeSection: AppSection = .home
    @State private var isShowingCustomTextSheet = false
    @State private var isShowingFontSheet = false
    @State private var windowSize: CGSize = .zero

    var body: some View {
        Group {
            switch activeSection {
            case .home, .basics, .sentences:
                HomeView(
                    store: store,
                    fontManager: fontManager,
                    activeSection: $activeSection,
                    onOpenPractice: { item, mode in
                        store.startPractice(with: item, overridePaperMode: mode)
                        activeSection = .practice
                    },
                    onOpenCustomSheet: {
                        isShowingCustomTextSheet = true
                    },
                    onOpenFontSheet: {
                        isShowingFontSheet = true
                    }
                )
            case .longform:
                LongformLibraryView(
                    store: store,
                    fontManager: fontManager,
                    longformStore: longformStore,
                    activeSection: $activeSection,
                    onOpenLongformWork: { work, pageIndex in
                        longformStore.openWork(work, pageIndex: pageIndex)
                        activeSection = .longformPractice
                    },
                    onOpenCustomSheet: {
                        isShowingCustomTextSheet = true
                    },
                    onOpenFontSheet: {
                        isShowingFontSheet = true
                    }
                )
            case .longformPractice:
                LongformPracticeView(
                    store: store,
                    fontManager: fontManager,
                    longformStore: longformStore,
                    onBackToLibrary: {
                        activeSection = .longform
                    },
                    onOpenFontManager: {
                        isShowingFontSheet = true
                    }
                )
            case .practice:
                PracticeView(
                    store: store,
                    fontManager: fontManager,
                    onGoHome: {
                        activeSection = .home
                    },
                    onOpenSentencePicker: {
                        isShowingCustomTextSheet = true
                    },
                    onOpenFontManager: {
                        isShowingFontSheet = true
                    }
                )
            case .history:
                HistoryGalleryView(
                    store: store,
                    fontManager: fontManager,
                    activeSection: $activeSection,
                    onOpenCustomSheet: {
                        isShowingCustomTextSheet = true
                    },
                    onOpenFontSheet: {
                        isShowingFontSheet = true
                    }
                )
            }
        }
        .preferredColorScheme(.light)
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { windowSize = geo.size }
                    .onChange(of: geo.size) { _, newSize in windowSize = newSize }
            }
        }
        #if DEBUG
        .onAppear(perform: applyDebugLaunchOptions)
        #endif
        .sheet(isPresented: $isShowingCustomTextSheet) {
            CustomTextSheetView(store: store, fontManager: fontManager) {
                activeSection = .practice
            }
            .sheetMinimumSize(width: 680, height: 520)
        }
        .sheet(isPresented: $isShowingFontSheet) {
            FontManagerSheetView(
                store: store,
                fontManager: fontManager,
                previewText: activeSection == .longformPractice
                    ? (longformStore.activeWork.pages.first?.previewLine ?? store.currentItem.text)
                    : store.currentItem.text
            )
            .sheetMinimumSize(width: 680, height: 540)
        }
        .environment(\.windowSize, windowSize)
    }
}

#if DEBUG
extension RootView {
    /// `DebugLaunchOptions`로 받은 화면 · 시트 · 연습 언어를 처음 한 번 적용한다.
    private func applyDebugLaunchOptions() {
        if let language = DebugLaunchOptions.language {
            store.switchPracticeLanguage(language)
        }
        if let size = DebugLaunchOptions.fontSize {
            store.fontSize = size
        }
        let lang = store.practiceLanguage
        if let section = DebugLaunchOptions.section {
            switch section {
            case .practice:
                store.startPractice(with: PracticeCurriculum.featured(for: lang))
            case .longformPractice:
                let works = LongformLibrary.works(for: lang)
                longformStore.openWork(works[min(1, works.count - 1)], pageIndex: 0)
            default:
                break
            }
            activeSection = section
        }
        switch DebugLaunchOptions.sheet {
        case "custom": isShowingCustomTextSheet = true
        case "font": isShowingFontSheet = true
        default: break
        }
    }
}
#endif
