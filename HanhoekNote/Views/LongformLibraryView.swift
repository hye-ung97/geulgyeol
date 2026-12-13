import SwiftUI

/// 01. 긴 글 필사 서재 (보관함 · 이어쓰기 히어로 · 작품 책장 · 내 긴 글 붙여넣기)
struct LongformLibraryView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @ObservedObject var longformStore: LongformStore
    @Binding var activeSection: AppSection

    var onOpenLongformWork: (LongformWork, Int?) -> Void
    var onOpenCustomSheet: () -> Void
    var onOpenFontSheet: () -> Void

    @State private var selectedGenre: LongformGenre? = nil // nil = 전체
    @State private var isShowingCustomPasteSheet = false
    @State private var completedWorkToInspect: LongformWork? = nil

    private var l10n: L10n { store.l10n }
    private var lang: PracticeLanguage { store.practiceLanguage }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: lang) }

    private var allWorks: [LongformWork] {
        longformStore.allWorks(for: lang)
    }

    private var filteredWorks: [LongformWork] {
        guard let genre = selectedGenre else { return allWorks }
        return allWorks.filter { $0.genre == genre }
    }

    var body: some View {
        GeometryReader { geo in
            let metrics = AdaptiveLayoutMetrics(size: geo.size)
            let isPortrait = metrics.usesStackedLayout

            Group {
                if isPortrait {
                    VStack(spacing: metrics.splitSpacing) {
                        portraitHeader
                        ScrollView {
                            libraryBody(isPortrait: true, compact: metrics.isCompactWidth)
                                .padding(metrics.sheetHorizontalPadding)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .padding(metrics.outerPadding)
                } else {
                    HStack(spacing: metrics.splitSpacing) {
                        AppNavigationSidebar(
                            store: store,
                            fontManager: fontManager,
                            longformCount: longformStore.totalWorksCount(for: lang),
                            activeSection: $activeSection,
                            onOpenCustomSheet: onOpenCustomSheet,
                            onOpenFontSheet: onOpenFontSheet
                        )
                        .frame(width: metrics.navSidebarWidth)

                        ScrollView {
                            libraryBody(isPortrait: false, compact: false)
                                .padding(metrics.sheetHorizontalPadding)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .padding(metrics.outerPadding)
                }
            }
            .background(Theme.bgLinen)
        }
        .sheet(isPresented: $isShowingCustomPasteSheet) {
            CustomLongformSheetView(
                store: store,
                longformStore: longformStore
            ) { createdWork in
                onOpenLongformWork(createdWork, 0)
            }
            .sheetMinimumSize(width: 640, height: 520)
        }
        .sheet(item: $completedWorkToInspect) { work in
            LongformCompletedSheetView(
                work: work,
                store: store,
                longformStore: longformStore,
                onReopenPage: { pageIdx in
                    completedWorkToInspect = nil
                    onOpenLongformWork(work, pageIdx)
                },
                onPickNext: {
                    completedWorkToInspect = nil
                }
            )
            .sheetMinimumSize(width: 680, height: 540)
        }
    }

    private var portraitHeader: some View {
        HStack {
            Button {
                activeSection = .home
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text(l10n.backToHome)
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Theme.inkSecondary)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(l10n.t("긴 글 필사 서재", "Long-Form Library"))
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(Theme.inkPrimary)

            Spacer()

            Button(action: onOpenFontSheet) {
                Text(l10n.fontsShort)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(Theme.surfacePaper)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private func libraryBody(isPortrait: Bool, compact: Bool) -> some View {
        let resumeWork = longformStore.resumeCandidate(for: lang)
        let resumeProg = longformStore.progress(for: resumeWork.id)

        return VStack(alignment: .leading, spacing: 20) {
            // 헤더 바 (좁은 창: 제목 아래에 전환 · 붙여넣기 줄)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    libraryHeading
                    Spacer()
                    PracticeLanguageSwitcher(store: store, compact: isPortrait)
                        .frame(width: isPortrait ? nil : 206)
                    pasteTextButton
                }

                VStack(alignment: .leading, spacing: 12) {
                    libraryHeading
                    HStack(spacing: 10) {
                        PracticeLanguageSwitcher(store: store, compact: true)
                            .fixedSize()
                        Spacer(minLength: 0)
                        pasteTextButton
                    }
                }
            }
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) {
                Divider().overlay(Theme.border)
            }

            // 이어 쓰기 히어로 카드
            resumeHeroCard(work: resumeWork, progress: resumeProg, isPortrait: isPortrait)

            // 장르 필터 칩
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: l10n.t("전체 작품 (\(allWorks.count))", "All (\(allWorks.count))"), active: selectedGenre == nil) {
                        selectedGenre = nil
                    }
                    ForEach(LongformGenre.allCases) { genre in
                        let count = allWorks.filter { $0.genre == genre }.count
                        if count > 0 || genre == .custom {
                            filterChip(title: "\(genreLabel(genre)) (\(count))", active: selectedGenre == genre) {
                                selectedGenre = genre
                            }
                        }
                    }
                }
            }

            // 작품 카드 그리드 (좁은 창: 한 칸)
            let cols = Array(repeating: GridItem(.flexible(), spacing: 14), count: compact ? 1 : (isPortrait ? 2 : 3))

            LazyVGrid(columns: cols, spacing: 14) {
                ForEach(filteredWorks) { work in
                    bookCard(work)
                }

                // 내 긴 글 붙여넣기 점선 카드
                Button {
                    isShowingCustomPasteSheet = true
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(l10n.t("내 책 · 일기", "My Book · Essay"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.butterInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.butter)
                            .clipShape(Capsule())

                        Text(l10n.t("+ 내 긴 글 직접 붙여넣기", "+ Paste Your Own Text"))
                            .font(.system(size: 15, weight: .heavy))
                            .foregroundStyle(Theme.inkPrimary)

                        Text(l10n.t(
                            "좋아하는 책 한 페이지나 영어 칼럼을 붙여넣으면 문단별로 자동 분할해 드려요",
                            "Paste any passage or poem and we'll split it into calm pages automatically"
                        ))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                        .multilineTextAlignment(.leading)

                        Spacer(minLength: 4)
                    }
                    .frame(maxWidth: .infinity, minHeight: 176, alignment: .topLeading)
                    .padding(16)
                    .background(Theme.surfaceSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.borderStrong, style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var libraryHeading: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(l10n.t("긴 글 필사 서재", "Long-Form Library"))
                .font(.system(size: 21, weight: .heavy))
                .foregroundStyle(Theme.inkPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(l10n.t(
                "시 전문과 짧은 산문을 연·문단별로 나누어 천천히 끝까지 써 내려가 보세요",
                "Transcribe full poems and essays stanza by stanza with automatic progress saving"
            ))
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Theme.inkSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pasteTextButton: some View {
        Button {
            isShowingCustomPasteSheet = true
        } label: {
            Text(l10n.t("+ 내 긴 글 붙여넣기", "+ Paste Text"))
                .font(.system(size: 12.5, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.surfacePaper)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(Theme.sage)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func resumeHeroCard(work: LongformWork, progress: LongformWorkProgress?, isPortrait: Bool) -> some View {
        let completedCount = progress?.completedPageIDs.count ?? 0
        let total = work.pages.count
        let pct = Int(round((progress?.completionRatio(totalPages: total) ?? 0) * 100))
        let targetIdx = progress?.lastPageIndex ?? 0
        let currentPage = work.pages.indices.contains(targetIdx) ? work.pages[targetIdx] : work.pages[0]
        let isCompleted = progress?.isCompleted(totalPages: total) == true

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text(completedCount > 0
                             ? (isCompleted ? l10n.t("완주한 작품", "Completed") : l10n.t("이어 쓰기", "Continue"))
                             : l10n.t("추천 긴 글 필사", "Featured Long-Form"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.butterInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.butter)
                            .clipShape(Capsule())

                        Text(completedCount > 0
                             ? l10n.t("\(completedCount) / \(total) 완료 · \(pct)%", "\(completedCount) / \(total) pages · \(pct)%")
                             : l10n.t("총 \(total)페이지 · 약 \(work.estimatedMinutes)분", "\(total) pages · ~\(work.estimatedMinutes) min"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.sage)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.sageSoft)
                            .clipShape(Capsule())
                    }

                    Text(currentPage.previewLine)
                        .font(fontManager.swiftUIFont(for: activeFont, size: lang == .english ? 23 : 21))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(2)

                    Text("\(work.author), 「\(work.title)」 · \(work.sourceLabel)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)

                    // 진행률 바
                    GeometryReader { barGeo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Theme.sageTrack)
                                .frame(height: 7)
                            Capsule()
                                .fill(Theme.sage)
                                .frame(width: max(completedCount > 0 ? 18 : 0, barGeo.size.width * CGFloat(pct) / 100.0), height: 7)
                        }
                    }
                    .frame(maxWidth: 340, maxHeight: 7)
                    .padding(.top, 2)
                }

                Spacer(minLength: 8)

                if !isPortrait {
                    VStack(alignment: .trailing, spacing: 12) {
                        // 연/문단 미니 맵
                        HStack(spacing: 6) {
                            ForEach(Array(work.pages.prefix(5).enumerated()), id: \.element.id) { idx, page in
                                let done = progress?.completedPageIDs.contains(page.id) == true
                                let isCurr = idx == targetIdx && completedCount > 0
                                Button {
                                    onOpenLongformWork(work, idx)
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(page.label)
                                            .font(.system(size: 10, weight: .bold))
                                            .lineLimit(1)
                                        Text(done ? "✓" : (isCurr ? "진행" : "·"))
                                            .font(.system(size: 10, weight: .bold))
                                    }
                                    .foregroundStyle(isCurr ? Theme.surfacePaper : (done ? Theme.sage : Theme.inkSubtle))
                                    .frame(width: 44, height: 46)
                                    .background(isCurr ? Theme.sage : (done ? Theme.sageSoft : Theme.surfaceCard))
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .stroke(isCurr || done ? Theme.sage : Theme.border, lineWidth: 1)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        HStack(spacing: 8) {
                            if isCompleted {
                                Button {
                                    completedWorkToInspect = work
                                } label: {
                                    Text(l10n.t("완주 노트 보기", "View Completed"))
                                        .font(.system(size: 12.5, weight: .bold))
                                        .foregroundStyle(Theme.inkPrimary)
                                        .padding(.horizontal, 14)
                                        .frame(height: 36)
                                        .background(Theme.surfaceCard)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                onOpenLongformWork(work, targetIdx)
                            } label: {
                                Text(completedCount > 0
                                     ? l10n.t("\(currentPage.label) 이어서 필사하기 →", "Continue \(currentPage.label) →")
                                     : l10n.t("1페이지부터 시작하기 →", "Start Transcribing →"))
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(Theme.surfacePaper)
                                    .padding(.horizontal, 16)
                                    .frame(height: 36)
                                    .background(Theme.sage)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if isPortrait {
                HStack(spacing: 10) {
                    Button {
                        onOpenLongformWork(work, targetIdx)
                    } label: {
                        Text(completedCount > 0
                             ? l10n.t("\(currentPage.label) 이어서 필사하기 →", "Continue \(currentPage.label) →")
                             : l10n.t("1페이지부터 시작하기 →", "Start Transcribing →"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.surfacePaper)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(Theme.sage)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    if isCompleted {
                        Button {
                            completedWorkToInspect = work
                        } label: {
                            Text(l10n.t("완주 노트 보기", "View Completed"))
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundStyle(Theme.inkPrimary)
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(20)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func bookCard(_ work: LongformWork) -> some View {
        let prog = longformStore.progress(for: work.id)
        let doneCount = prog?.completedPageIDs.count ?? 0
        let total = work.pages.count
        let isDone = prog?.isCompleted(totalPages: total) == true

        return Button {
            onOpenLongformWork(work, nil)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(genreLabel(work.genre))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.sage)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Theme.sageSoft)
                        .clipShape(Capsule())
                    Spacer()
                    Text(l10n.t("\(total)페이지 · 약 \(work.estimatedMinutes)분", "\(total)p · ~\(work.estimatedMinutes)m"))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSecondary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(work.title)
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(1)
                    Text("\(work.author) · \(work.sourceLabel)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                }

                Text(work.excerpt)
                    .font(fontManager.swiftUIFont(for: activeFont, size: lang == .english ? 16 : 15))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineSpacing(4)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 4)

                HStack {
                    if isDone {
                        Text(l10n.t("완주 ✓ (100%)", "Completed ✓"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.sage)
                    } else if doneCount > 0 {
                        Text(l10n.t("\(doneCount) / \(total) 진행 중", "\(doneCount) / \(total) in progress"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.sage)
                    } else {
                        Text("\(doneCount) / \(total)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.inkSubtle)
                    }

                    Spacer()

                    if isDone {
                        Button {
                            completedWorkToInspect = work
                        } label: {
                            Text(l10n.t("모아보기", "Archive"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.sage)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Theme.sageSoft)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Text(doneCount > 0 ? l10n.t("이어쓰기 →", "Resume →") : l10n.t("시작하기 →", "Start →"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)
                    }
                }
                .padding(.top, 8)
                .overlay(alignment: .top) { Divider().overlay(Theme.ruleMid) }
            }
            .frame(maxWidth: .infinity, minHeight: 176, alignment: .topLeading)
            .padding(16)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isDone ? Theme.sage : Theme.border, lineWidth: isDone ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            if isDone {
                Button {
                    completedWorkToInspect = work
                } label: {
                    Label(l10n.t("완주 작품 모아보기", "View Completed Pages"), systemImage: "book.pages")
                }
            }
            if work.isCustom {
                Button(role: .destructive) {
                    longformStore.deleteCustomWork(work)
                } label: {
                    Label(l10n.delete, systemImage: "trash")
                }
            }
        }
    }

    private func filterChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(active ? Theme.sageSoft : Theme.surfaceSoft)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? Theme.sage : Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func genreLabel(_ genre: LongformGenre) -> String {
        switch genre {
        case .poetry: return l10n.t("시 전문", "Poetry")
        case .essay: return l10n.t("수필 · 산문", "Essays")
        case .fiction: return l10n.t("단편소설", "Fiction")
        case .custom: return l10n.t("내 긴 글", "Custom")
        }
    }
}

/// 내 긴 글 직접 붙여넣기 시트 (빈 줄/문장 기준 자동 페이지 분할 미리보기 지원)
struct CustomLongformSheetView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var longformStore: LongformStore
    var onCreated: (LongformWork) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var titleText: String = ""
    @State private var bodyText: String = ""

    private var l10n: L10n { store.l10n }

    private var previewPagesCount: Int {
        let trimmed = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        return LongformWork.makeCustomWork(title: titleText, rawText: trimmed, fallbackLanguage: store.practiceLanguage).pages.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(l10n.t("내 긴 글 붙여넣기", "Paste Long-Form Text"))
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.t(
                        "좋아하는 책 한 페이지, 시 전문, 영어 기사를 붙여넣으면 연·문단별로 자동 분할됩니다",
                        "Paste a poem, book excerpt, or essay — it will split automatically into practice pages"
                    ))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                Button(l10n.close) { dismiss() }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    .buttonStyle(.plain)
            }
            .padding(.bottom, 10)
            .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }

            VStack(alignment: .leading, spacing: 6) {
                Text(l10n.t("작품 제목 (선택)", "Title (optional)"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.inkSecondary)
                TextField(l10n.t("예: 내가 좋아하는 책 구절", "e.g. Favorite Book Chapter"), text: $titleText)
                    .font(.system(size: 15, weight: .semibold))
                    .padding(12)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(l10n.t("본문 입력 (빈 줄로 문단·연을 나누면 그대로 페이지가 나뉩니다)", "Body text (blank lines separate pages)"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    if previewPagesCount > 0 {
                        Text(l10n.t("자동 분할: \(previewPagesCount)페이지", "Auto-split: \(previewPagesCount) pages"))
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(Theme.sage)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(Theme.sageSoft)
                            .clipShape(Capsule())
                    }
                }

                TextEditor(text: $bodyText)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.inkPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .frame(minHeight: 220)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.sage, lineWidth: 1.5))
            }

            Spacer(minLength: 4)

            HStack {
                Text(l10n.t("기기에 자동 저장되어 이어쓰기할 수 있습니다", "Saved locally so you can resume anytime"))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                Spacer()
                Button(l10n.cancel) { dismiss() }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .padding(.horizontal, 14)
                    .frame(height: 38)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    .buttonStyle(.plain)

                Button {
                    let created = longformStore.addCustomWork(
                        title: titleText,
                        rawText: bodyText,
                        fallbackLanguage: store.practiceLanguage
                    )
                    dismiss()
                    onCreated(created)
                } label: {
                    Text(l10n.t("긴 글 필사 시작하기", "Start Transcribing"))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.surfacePaper)
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Theme.inkSubtle : Theme.sage)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.top, 10)
            .overlay(alignment: .top) { Divider().overlay(Theme.border) }
        }
        .padding(26)
        .background(Theme.surfacePaper)
    }
}
