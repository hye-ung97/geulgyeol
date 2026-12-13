import SwiftUI

/// 앱 최상위 루트 컨테이너 (홈 / 연습 / 기록 + 문장 입력·글꼴 관리 시트)
struct RootView: View {
    @StateObject private var fontManager = FontManager()
    @StateObject private var store = PracticeStore()

    @State private var activeSection: AppSection = .home
    @State private var isShowingCustomTextSheet = false
    @State private var isShowingFontSheet = false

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
        .sheet(isPresented: $isShowingCustomTextSheet) {
            CustomTextSheetView(store: store, fontManager: fontManager) {
                activeSection = .practice
            }
            .frame(minWidth: 680, minHeight: 520)
        }
        .sheet(isPresented: $isShowingFontSheet) {
            FontManagerSheetView(
                store: store,
                fontManager: fontManager,
                previewText: store.currentItem.text
            )
            .frame(minWidth: 680, minHeight: 540)
        }
    }
}
