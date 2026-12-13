import SwiftUI

/// 01. 홈 / 보관함 화면 (앱 진입 메인 — 한글/영어 연습 모드 & 글로벌 UI 언어 지원)
struct HomeView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @Binding var activeSection: AppSection
    var onOpenPractice: (PracticeItem, PaperLayoutMode?) -> Void
    var onOpenCustomSheet: () -> Void
    var onOpenFontSheet: () -> Void

    private var l10n: L10n { store.l10n }
    private var lang: PracticeLanguage { store.practiceLanguage }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: lang) }

    var body: some View {
        GeometryReader { geo in
            let metrics = AdaptiveLayoutMetrics(size: geo.size)
            let isPortrait = metrics.isPortrait

            if isPortrait {
                VStack(spacing: metrics.splitSpacing) {
                    portraitHeader
                    ScrollView {
                        mainContent
                            .padding(metrics.sheetHorizontalPadding)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.surfacePaper)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
                .padding(metrics.outerPadding)
                .background(Theme.bgLinen)
            } else {
                HStack(spacing: metrics.splitSpacing) {
                    AppNavigationSidebar(
                        store: store,
                        fontManager: fontManager,
                        activeSection: $activeSection,
                        onOpenCustomSheet: onOpenCustomSheet,
                        onOpenFontSheet: onOpenFontSheet
                    )
                    .frame(width: metrics.navSidebarWidth)

                    ScrollView {
                        mainContent
                            .padding(metrics.sheetHorizontalPadding)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.surfacePaper)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
                .padding(metrics.outerPadding)
                .background(Theme.bgLinen)
            }
        }
    }

    private var portraitHeader: some View {
        HStack {
            HStack(spacing: 10) {
                Image("BrandMark")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(Theme.border, lineWidth: 1)
                    )
                VStack(alignment: .leading, spacing: 1) {
                    Text(l10n.appName)
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.appTagline)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            Spacer()
            HStack(spacing: 8) {
                Button {
                    activeSection = activeSection == .home ? .basics : .home
                } label: {
                    Text(activeSection == .home ? l10n.coursesShort : l10n.backShort)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    activeSection = .history
                } label: {
                    Text("\(l10n.recordsShort) (\(store.savedRecords.count))")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: onOpenFontSheet) {
                    Text(l10n.fontsShort)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 22) {
            // 상단 인사 헤더 + 한/영 연습 전환 + 내 문장 버튼
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(sectionHeading)
                            .font(.system(size: 21, weight: .heavy))
                            .foregroundStyle(Theme.inkPrimary)
                        Text(l10n.streakAndFontSubtitle(streakDays: store.streakDays, fontName: activeFont.displayName))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.inkSecondary)
                    }
                    Spacer()

                    PracticeLanguageSwitcher(store: store, compact: false)
                        .frame(width: 210)

                    Button(action: onOpenCustomSheet) {
                        Text(l10n.addCustomPromptCTA)
                            .font(.system(size: 13, weight: .bold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .foregroundStyle(Theme.surfacePaper)
                            .padding(.horizontal, 15)
                            .frame(height: 36)
                            .background(Theme.sage)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) {
                Divider().overlay(Theme.border)
            }

            if activeSection == .basics {
                courseListView(
                    title: lang == .english
                        ? l10n.t("기초 알파벳 & 다이어리 헤더 코스", "Alphabet Basics & Planner Headers")
                        : l10n.t("기초 획 · 자모 & 받침 균형 코스", "Hangul Basics & Batchim Balance"),
                    items: PracticeCurriculum.basicsItems(for: lang) + PracticeCurriculum.secondaryItems(for: lang)
                )
            } else if activeSection == .sentences {
                let langSentences = PracticeCurriculum.sentenceItems(for: lang)
                ForEach(PracticeContentKind.allCases) { kind in
                    let items = langSentences.filter { $0.source?.kind == kind }
                    if !items.isEmpty {
                        courseListView(title: "\(l10n.contentKindName(kind)) · \(items.count)", items: items)
                    }
                }
                let langCustoms = store.customItems.filter { $0.language == lang }
                if !langCustoms.isEmpty {
                    courseListView(title: l10n.myAddedSentences, items: langCustoms)
                }
            } else {
                homeOverviewContent
            }
        }
    }

    private var sectionHeading: String {
        switch activeSection {
        case .basics: return l10n.basicsHeading
        case .sentences: return l10n.sentencesHeading
        default: return l10n.homeGreeting
        }
    }

    private var homeOverviewContent: some View {
        let featured = PracticeCurriculum.featured(for: lang)
        let basics = PracticeCurriculum.basicsItems(for: lang)
        let secondary = PracticeCurriculum.secondaryItems(for: lang)
        let proverbs = PracticeCurriculum.proverbItems(for: lang)

        return VStack(alignment: .leading, spacing: 22) {
            // 오늘의 5분 필사 히어로 카드
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Text(l10n.todayBadge)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.butterInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.butter)
                            .clipShape(Capsule())

                        if lang == .english {
                            Text(l10n.t("4선 영어 가이드", "4-Line English Guide"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.sage)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Theme.sageSoft)
                                .clipShape(Capsule())
                        }
                    }

                    Text(featured.text)
                        .font(fontManager.swiftUIFont(for: activeFont, size: lang == .english ? 28 : 24))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineSpacing(6)

                    if let source = featured.source {
                        PracticeAttributionView(source: source, isLink: true)
                    }

                    Text(l10n.heroMetaLine(practiceLanguage: lang, fontSize: Int(store.fontSize)))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)

                    HStack(spacing: 10) {
                        Button {
                            onOpenPractice(featured, .hybrid)
                        } label: {
                            Text(l10n.startPracticeCTA)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.surfacePaper)
                                .padding(.horizontal, 16)
                                .frame(height: 36)
                                .background(Theme.sage)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        Button {
                            activeSection = .sentences
                        } label: {
                            Text(l10n.browseSentencesCTA)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.inkPrimary)
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)
                }

                Spacer(minLength: 10)

                // 핵심 글자 미리보기
                VStack(spacing: 10) {
                    Text(l10n.focusCharsTitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.inkSecondary)

                    HStack(spacing: 8) {
                        ForEach(Array(featured.focusCharacters.prefix(3)), id: \.self) { ch in
                            Text(ch)
                                .font(fontManager.swiftUIFont(for: activeFont, size: lang == .english ? 24 : 28))
                                .foregroundStyle(Theme.sage)
                                .frame(width: 54, height: 52)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Theme.gridOuter, lineWidth: 1))
                        }
                    }

                    Text(l10n.fontAppliedLabel(activeFont.displayName))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSubtle)
                        .lineLimit(1)
                }
                .padding(16)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.gridOuter, lineWidth: 1.5))
            }
            .padding(22)
            .background(Theme.surfaceSoft)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous).stroke(Theme.border, lineWidth: 1))

            // 기초 · 추천 연습 코스 3종 (한글 / 영어 맞춤 표시)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(l10n.recommendedCourses)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    if lang == .english {
                        courseCard(
                            glyph: "Aa Bb",
                            title: l10n.t("기초 알파벳 A–Z", "Alphabet A – Z"),
                            desc: l10n.t("4선 가이드로 대·소문자 높이 비율 익히기", "Master ascender, x-height & descender ratios")
                        ) {
                            if let first = basics.first { onOpenPractice(first, .gridOnly) }
                        }

                        courseCard(
                            glyph: "Mon · Dec",
                            title: l10n.t("다이어리 · 날짜 헤더", "Planner & Dates"),
                            desc: l10n.t("굿노트에서 가장 자주 쓰는 요일·월·제목 연습", "Essential GoodNotes headers, days & months")
                        ) {
                            if let first = secondary.first { onOpenPractice(first, .linedOnly) }
                        }

                        courseCard(
                            glyph: "Quotes",
                            title: l10n.t("영어 속담 · 명언 · 시구", "Proverbs · Quotes · Poetry"),
                            desc: l10n.t("팬그램과 고전 영문장으로 자간·리듬 연습", "Classic pangrams, quotes & poems on 4-line paper")
                        ) {
                            if let first = proverbs.first { onOpenPractice(first, .linedOnly) }
                        }
                    } else {
                        courseCard(
                            glyph: "ㄱ ㄴ ㄷ",
                            title: l10n.t("기초 획 · 자모 14자", "Hangul Consonants"),
                            desc: l10n.t("가로·세로 균형과 기본 자음 모양 잡기", "Build clean horizontal & vertical stroke balance")
                        ) {
                            if let first = basics.first { onOpenPractice(first, .gridOnly) }
                        }

                        courseCard(
                            glyph: "봄 달 별",
                            title: l10n.t("받침 균형 잡기", "Batchim Balance"),
                            desc: l10n.t("글자가 기울어지지 않는 받침 위치 연습", "Keep final consonants steady inside each square")
                        ) {
                            if let first = secondary.first { onOpenPractice(first, .gridOnly) }
                        }

                        courseCard(
                            glyph: "속담 · 시",
                            title: l10n.t("속담 · 명언 · 시구", "Proverbs · Quotes · Poetry"),
                            desc: l10n.t("마음에 남는 문장으로 자간·행간 연습", "Practice spacing & flow with curated Korean lines")
                        ) {
                            if let first = proverbs.first { onOpenPractice(first, .linedOnly) }
                        }
                    }
                }
            }

            // 최근 저장한 내 연습
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(l10n.recentSavedTitle)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Button {
                        activeSection = .history
                    } label: {
                        Text(l10n.compareBeforeAfterCTA)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.sage)
                    }
                    .buttonStyle(.plain)
                }

                if store.savedRecords.isEmpty {
                    HStack {
                        Text(l10n.emptySavedHome)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                    }
                    .padding(18)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        ForEach(Array(store.savedRecords.prefix(3))) { record in
                            Button {
                                activeSection = .history
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    if let uiImage = store.loadRecordImage(for: record) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(height: 78)
                                            .clipped()
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.gridInner, lineWidth: 1))
                                    } else {
                                        Text(record.text)
                                            .font(fontManager.swiftUIFont(for: activeFont, size: 15))
                                            .foregroundStyle(Theme.sage)
                                            .lineLimit(1)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .frame(height: 54)
                                            .padding(.horizontal, 12)
                                            .background(Theme.surfacePaper)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    HStack {
                                        Text(record.createdAt, format: .dateTime.month().day())
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(Theme.inkPrimary)
                                        Spacer()
                                        Text(l10n.paperModeName(record.paperMode, practiceLanguage: lang))
                                            .font(.system(size: 11))
                                            .foregroundStyle(Theme.inkSecondary)
                                    }
                                }
                                .padding(12)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func courseCard(glyph: String, title: String, desc: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Text(glyph)
                    .font(fontManager.swiftUIFont(for: activeFont, size: lang == .english ? 28 : 26))
                    .foregroundStyle(Theme.sage)
                    .lineLimit(1)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(desc)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func courseListView(title: String, items: [PracticeItem]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.inkSecondary)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                ForEach(items) { item in
                    Button {
                        onOpenPractice(item, item.recommendedPaper)
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(l10n.itemBadgeLabel(item))
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.sage)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Theme.sageSoft)
                                    .clipShape(Capsule())
                                Spacer()
                                Text(l10n.paperModeName(item.recommendedPaper, practiceLanguage: item.language))
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.inkSubtle)
                            }
                            Text(item.text)
                                .font(fontManager.swiftUIFont(for: fontManager.selectedFont(for: item.language), size: item.language == .english ? 20 : 18))
                                .foregroundStyle(Theme.inkPrimary)
                                .lineLimit(item.source?.kind == .poetry ? nil : 2)
                                .multilineTextAlignment(.leading)
                            if let source = item.source {
                                PracticeAttributionView(source: source)
                            }
                            Text(item.subtitle)
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.inkSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// 홈 / 기록 화면 공용 좌측 내비게이션 사이드바
struct AppNavigationSidebar: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @Binding var activeSection: AppSection
    var onOpenCustomSheet: () -> Void
    var onOpenFontSheet: () -> Void

    private var l10n: L10n { store.l10n }
    private var lang: PracticeLanguage { store.practiceLanguage }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 브랜드 헤더
            HStack(spacing: 10) {
                Image("BrandMark")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 38, height: 38)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Theme.border, lineWidth: 1)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.appName)
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.appTagline)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.bottom, 18)
            .overlay(alignment: .bottom) {
                Divider().overlay(Theme.border)
            }

            // 메뉴 리스트
            VStack(spacing: 5) {
                navRow(icon: "house", title: l10n.navHome, count: nil, active: activeSection == .home) {
                    activeSection = .home
                }
                navRow(
                    icon: "square.grid.2x2",
                    title: l10n.navBasics,
                    count: "\(PracticeCurriculum.basicsItems(for: lang).count + PracticeCurriculum.secondaryItems(for: lang).count)",
                    active: activeSection == .basics
                ) {
                    activeSection = .basics
                }
                navRow(
                    icon: "text.alignleft",
                    title: l10n.navSentences,
                    count: "\(PracticeCurriculum.sentenceItems(for: lang).count)",
                    active: activeSection == .sentences
                ) {
                    activeSection = .sentences
                }
                navRow(icon: "pencil.line", title: l10n.navCustom, count: nil, active: false) {
                    onOpenCustomSheet()
                }
                navRow(
                    icon: "photo.on.rectangle.angled",
                    title: l10n.navHistory,
                    count: "\(store.savedRecords.count)",
                    active: activeSection == .history
                ) {
                    activeSection = .history
                }
                navRow(
                    icon: "textformat",
                    title: l10n.navFonts,
                    count: "\(fontManager.totalFontCount)",
                    active: false
                ) {
                    onOpenFontSheet()
                }
            }
            .padding(.top, 16)

            Spacer()

            // 하단 Apple Pencil 상태 카드
            VStack(alignment: .leading, spacing: 4) {
                Text(l10n.pencilSettingsTitle)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                Text(l10n.pencilSettingsSub)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSecondary)
                Toggle(isOn: $store.isPencilOnly) {
                    Text(l10n.palmRejectionToggle)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.inkPrimary)
                }
                .tint(Theme.sage)
                .padding(.top, 4)
            }
            .padding(14)
            .background(Theme.surfaceSoft)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
        .padding(18)
        .background(Theme.surfacePaper)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func navRow(icon: String, title: String, count: String?, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 18)
                    Text(title)
                        .font(.system(size: 13, weight: active ? .bold : .semibold))
                        .lineLimit(1)
                }
                Spacer()
                if let count {
                    Text(count)
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(active ? Theme.sage : Theme.inkSubtle)
                }
            }
            .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(active ? Theme.sageSoft : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
