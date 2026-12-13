import SwiftUI

/// 01. 홈 / 보관함 화면 (앱 진입 메인)
struct HomeView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @Binding var activeSection: AppSection
    var onOpenPractice: (PracticeItem, PaperLayoutMode?) -> Void
    var onOpenCustomSheet: () -> Void
    var onOpenFontSheet: () -> Void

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
                    Text("글결")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("내 글씨의 결을 다듬는 노트")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            Spacer()
            HStack(spacing: 8) {
                Button {
                    activeSection = activeSection == .home ? .basics : .home
                } label: {
                    Text(activeSection == .home ? "코스 목록" : "홈")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    activeSection = .history
                } label: {
                    Text("기록 (\(store.savedRecords.count))")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: onOpenFontSheet) {
                    Text("글꼴")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 12)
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
            // 상단 인사 헤더
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(sectionHeading)
                        .font(.system(size: 21, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("\(store.streakDays > 0 ? "\(store.streakDays)일 연습 기록 · " : "")현재 폰트: \(fontManager.selectedFont.displayName)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                Button(action: onOpenCustomSheet) {
                    Text("+ 내 문장 바로 연습")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.surfacePaper)
                        .padding(.horizontal, 16)
                        .frame(height: 38)
                        .background(Theme.sage)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) {
                Divider().overlay(Theme.border)
            }

            if activeSection == .basics {
                courseListView(
                    title: "기초 획 · 자모 & 받침 균형 코스",
                    items: PracticeCurriculum.basicsItems + PracticeCurriculum.batchimItems
                )
            } else if activeSection == .sentences {
                ForEach(PracticeContentKind.allCases) { kind in
                    let items = PracticeCurriculum.sentenceItems.filter { $0.source?.kind == kind }
                    courseListView(title: "\(kind.rawValue) · \(items.count)개", items: items)
                }
                if !store.customItems.isEmpty {
                    courseListView(title: "내가 추가한 문장", items: store.customItems)
                }
            } else {
                homeOverviewContent
            }
        }
    }

    private var sectionHeading: String {
        switch activeSection {
        case .basics: return "기초 획 · 자모 · 받침 집중 교정"
        case .sentences: return "속담 · 명언 · 시구 필사"
        default: return "오늘도 차분하게 한 줄 써볼까요?"
        }
    }

    private var homeOverviewContent: some View {
        VStack(alignment: .leading, spacing: 22) {
            // 오늘의 5분 필사 히어로 카드
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("오늘의 5분 필사")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.butterInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.butter)
                        .clipShape(Capsule())

                    Text(PracticeCurriculum.dailyFeatured.text)
                        .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 24))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineSpacing(6)

                    if let source = PracticeCurriculum.dailyFeatured.source {
                        PracticeAttributionView(source: source, isLink: true)
                    }

                    Text("칸 교정 5글자 + 문장 줄노트 · 글씨 크기 \(Int(store.fontSize))pt")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)

                    HStack(spacing: 10) {
                        Button {
                            onOpenPractice(PracticeCurriculum.dailyFeatured, .hybrid)
                        } label: {
                            Text("바로 연습 시작 →")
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
                            Text("다른 문장 보기")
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
                    Text("오늘의 핵심 글자")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.inkSecondary)

                    HStack(spacing: 8) {
                        ForEach(Array(PracticeCurriculum.dailyFeatured.focusCharacters.prefix(3)), id: \.self) { ch in
                            Text(ch)
                                .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 28))
                                .foregroundStyle(Theme.sage)
                                .frame(width: 52, height: 52)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Theme.gridOuter, lineWidth: 1))
                        }
                    }

                    Text("\(fontManager.selectedFont.displayName) 적용")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSubtle)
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

            // 기초 · 추천 연습 코스 3종
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("기초 · 추천 연습 코스")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    courseCard(
                        glyph: "ㄱ ㄴ ㄷ",
                        title: "기초 획 · 자모 14자",
                        desc: "가로·세로 균형과 기본 자음 모양 잡기"
                    ) {
                        onOpenPractice(PracticeCurriculum.basicsItems[0], .gridOnly)
                    }

                    courseCard(
                        glyph: "봄 달 별",
                        title: "받침 균형 잡기",
                        desc: "글자가 기울어지지 않는 받침 위치 연습"
                    ) {
                        onOpenPractice(PracticeCurriculum.batchimItems[0], .gridOnly)
                    }

                    courseCard(
                        glyph: "속담 · 시",
                        title: "속담 · 명언 · 시구",
                        desc: "마음에 남는 문장으로 자간·행간 연습"
                    ) {
                        onOpenPractice(PracticeCurriculum.proverbItems[0], .linedOnly)
                    }
                }
            }

            // 최근 저장한 내 연습
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("최근 저장한 내 연습")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Button {
                        activeSection = .history
                    } label: {
                        Text("전/후 비교 보기 →")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.sage)
                    }
                    .buttonStyle(.plain)
                }

                if store.savedRecords.isEmpty {
                    HStack {
                        Text("아직 저장된 연습 기록이 없습니다. 오늘 첫 연습을 마친 뒤 '기록 저장'을 눌러보세요!")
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
                                            .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 15))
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
                                        Text(record.paperMode.rawValue)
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
                    .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 26))
                    .foregroundStyle(Theme.sage)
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
                                Text(item.contentLabel)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.sage)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Theme.sageSoft)
                                    .clipShape(Capsule())
                                Spacer()
                                Text(item.recommendedPaper.rawValue)
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.inkSubtle)
                            }
                            Text(item.text)
                                .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 18))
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
                    Text("글결")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("내 글씨의 결을 다듬는 노트")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
            .padding(.bottom, 18)
            .overlay(alignment: .bottom) {
                Divider().overlay(Theme.border)
            }

            // 메뉴 리스트
            VStack(spacing: 5) {
                navRow(icon: "house", title: "홈 · 오늘의 필사", count: nil, active: activeSection == .home) {
                    activeSection = .home
                }
                navRow(
                    icon: "square.grid.2x2",
                    title: "기초 획 · 자모 · 받침",
                    count: "\(PracticeCurriculum.basicsItems.count + PracticeCurriculum.batchimItems.count)",
                    active: activeSection == .basics
                ) {
                    activeSection = .basics
                }
                navRow(
                    icon: "text.alignleft",
                    title: "속담 · 명언 · 시구",
                    count: "\(PracticeCurriculum.sentenceItems.count)",
                    active: activeSection == .sentences
                ) {
                    activeSection = .sentences
                }
                navRow(icon: "pencil.line", title: "내 문장 자유 연습", count: nil, active: false) {
                    onOpenCustomSheet()
                }
                navRow(
                    icon: "photo.on.rectangle.angled",
                    title: "연습 기록 갤러리",
                    count: "\(store.savedRecords.count)",
                    active: activeSection == .history
                ) {
                    activeSection = .history
                }
                navRow(
                    icon: "textformat",
                    title: "글꼴 관리",
                    count: "\(fontManager.allFonts.count)",
                    active: false
                ) {
                    onOpenFontSheet()
                }
            }
            .padding(.top, 16)

            Spacer()

            // 하단 Apple Pencil 상태 카드
            VStack(alignment: .leading, spacing: 4) {
                Text("Apple Pencil 필기 설정")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                Text("만년필 필압 · 각도 반영 지원")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSecondary)
                Toggle(isOn: $store.isPencilOnly) {
                    Text("손바닥 터치 무시")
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
