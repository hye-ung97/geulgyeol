import PencilKit
import SwiftUI

/// 02(시안 A: 따라쓰기 줄노트 · 추천 기본) & 03(시안 B: 보고 쓰기 분할) 통합 긴 글 필사 화면
struct LongformPracticeView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @ObservedObject var longformStore: LongformStore

    var onBackToLibrary: () -> Void
    var onOpenFontManager: () -> Void

    @StateObject private var canvasController = CanvasController()
    @State private var isSidebarVisible = true
    @State private var isCompareOverlayOn = false
    @State private var activeReferenceLineIndex = 0
    @State private var saveToastVisible = false
    @State private var isShowingCompletedSheet = false
    @State private var autoSaveTask: Task<Void, Never>? = nil

    private var l10n: L10n { store.l10n }
    private var work: LongformWork { longformStore.activeWork }
    private var pageIndex: Int {
        max(0, min(work.pages.count - 1, longformStore.activePageIndex))
    }
    private var currentPage: LongformPage { work.pages[pageIndex] }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: work.language) }
    private var progress: LongformWorkProgress? { longformStore.progress(for: work.id) }

    var body: some View {
        GeometryReader { geo in
            let metrics = AdaptiveLayoutMetrics(size: geo.size)
            let isPortrait = metrics.usesStackedLayout

            ZStack(alignment: .top) {
                Theme.bgLinen.ignoresSafeArea()

                if isPortrait {
                    VStack(spacing: metrics.splitSpacing) {
                        portraitTopBar(metrics: metrics)
                        practiceSheet(metrics: metrics)
                    }
                    .padding(metrics.outerPadding)
                } else {
                    HStack(spacing: metrics.splitSpacing) {
                        if isSidebarVisible && longformStore.writeMode == .trace {
                            traceSidebar
                                .frame(width: metrics.practiceSidebarWidth)
                                .transition(.move(edge: .leading).combined(with: .opacity))
                        }

                        practiceSheet(metrics: metrics)
                    }
                    .padding(metrics.outerPadding)
                }

                if saveToastVisible {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.surfacePaper)
                        Text(l10n.savedToast)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.surfacePaper)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Theme.sage)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.16), radius: 12, y: 4)
                    .padding(.top, 24)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        .onAppear {
            loadCurrentPageDrawing()
        }
        .onDisappear {
            flushAutoSaveImmediately()
        }
        .onChange(of: longformStore.activePageIndex) { _, _ in
            activeReferenceLineIndex = 0
            loadCurrentPageDrawing()
        }
        .onChange(of: longformStore.activeWork.id) { _, _ in
            activeReferenceLineIndex = 0
            loadCurrentPageDrawing()
        }
        .sheet(isPresented: $isShowingCompletedSheet) {
            LongformCompletedSheetView(
                work: work,
                store: store,
                longformStore: longformStore,
                onReopenPage: { idx in
                    isShowingCompletedSheet = false
                    switchPage(to: idx)
                },
                onPickNext: {
                    isShowingCompletedSheet = false
                    flushAutoSaveImmediately()
                    onBackToLibrary()
                }
            )
            .sheetMinimumSize(width: 680, height: 540)
        }
    }

    // MARK: - Landscape Left Sidebar (시안 A: 따라쓰기 전용 위젯 사이드바)
    private var traceSidebar: some View {
        let completedCount = progress?.completedPageIDs.count ?? 0
        let total = work.pages.count
        let pct = Int(round((progress?.completionRatio(totalPages: total) ?? 0) * 100))

        return ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 12) {
                // 1. 작품 & 연/문단 목차 카드
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Button {
                            flushAutoSaveImmediately()
                            onBackToLibrary()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 11, weight: .bold))
                                Text(l10n.t("서재로", "Library"))
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundStyle(Theme.inkSecondary)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Text("\(pageIndex + 1) / \(total) · \(pct)%")
                            .font(.system(size: 11, weight: .bold).monospacedDigit())
                            .foregroundStyle(Theme.sage)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Theme.sageSoft)
                            .clipShape(Capsule())
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(work.title)
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundStyle(Theme.inkPrimary)
                        Text("\(work.author) · \(work.sourceLabel)")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.inkSecondary)
                    }

                    VStack(spacing: 5) {
                        ForEach(Array(work.pages.enumerated()), id: \.element.id) { idx, page in
                            let isCurrent = idx == pageIndex
                            let isDone = progress?.completedPageIDs.contains(page.id) == true
                            Button {
                                switchPage(to: idx)
                            } label: {
                                HStack(spacing: 6) {
                                    Text("\(page.label) · \(page.previewLine)")
                                        .font(.system(size: 11.5, weight: isCurrent ? .heavy : .medium))
                                        .lineLimit(1)
                                    Spacer(minLength: 4)
                                    Text(isCurrent
                                         ? l10n.t("필사 중", "Now")
                                         : (isDone ? "✓" : l10n.t("대기", "·")))
                                        .font(.system(size: 10.5, weight: .bold))
                                }
                                .foregroundStyle(isCurrent ? Theme.sage : (isDone ? Theme.inkPrimary : Theme.inkSecondary))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(isCurrent ? Theme.sageSoft : (isDone ? Theme.surfaceCard : Theme.surfaceSoft))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(isCurrent ? Theme.sage : Theme.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if completedCount >= total {
                        Button {
                            flushAutoSaveImmediately()
                            isShowingCompletedSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "book.pages.fill")
                                    .font(.system(size: 12))
                                Text(l10n.t("완주 작품 모아보기 →", "View Completed Book →"))
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundStyle(Theme.sage)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Theme.sageSoft)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .paperCard(radius: Theme.radiusWidget, padding: 15)

                // 2. 필사 방식 (따라쓰기 ↔ 보고 쓰기) + 글씨 크기 + 투명도
                VStack(alignment: .leading, spacing: 10) {
                    Text(l10n.t("필사 방식", "Writing Mode"))
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)

                    writeModeToggle

                    HStack {
                        Text(l10n.fontSize)
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)
                        Spacer()
                        HStack(spacing: 6) {
                            stepButton(symbol: "-") { store.fontSize = max(24, store.fontSize - 2) }
                            Text("\(Int(store.fontSize))pt")
                                .font(.system(size: 17, weight: .heavy).monospacedDigit())
                                .foregroundStyle(Theme.sage)
                                .frame(minWidth: 44)
                            stepButton(symbol: "+") { store.fontSize = min(56, store.fontSize + 2) }
                        }
                    }
                    Slider(value: $store.fontSize, in: 24...56, step: 1)
                        .tint(Theme.sage)

                    HStack {
                        Text(l10n.guideOpacity)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                        Text("\(Int(store.guideOpacity * 100))%")
                            .font(.system(size: 12.5, weight: .bold).monospacedDigit())
                            .foregroundStyle(Theme.inkPrimary)
                    }
                    Slider(value: $store.guideOpacity, in: 0.08...0.60, step: 0.02)
                        .tint(Theme.sage)
                }
                .paperCard(radius: Theme.radiusWidget, padding: 15)

                // 3. 연습 글꼴 위젯 (옵션 B)
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text(l10n.practiceFont)
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)
                        Spacer()
                        Text(l10n.fontCountBadge(fontManager.allFonts(for: work.language).count))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.inkSubtle)
                    }

                    Button(action: onOpenFontManager) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(activeFont.displayName)
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(Theme.sage)
                                    .lineLimit(1)
                                Spacer()
                                Text(l10n.changeFont)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.sage)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Theme.sageSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                            }

                            Text(currentPage.previewLine)
                                .font(fontManager.swiftUIFont(for: activeFont, size: work.language == .english ? 18 : 16))
                                .foregroundStyle(Theme.inkPrimary)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(11)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.sage, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)

                    let others = fontManager.quickSwitchCandidates(for: work.language)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7)], spacing: 7) {
                        ForEach(others) { font in
                            Button {
                                fontManager.selectFont(font, for: work.language)
                            } label: {
                                Text(shortFontLabel(font.displayName))
                                    .font(fontManager.swiftUIFont(for: font, size: work.language == .english ? 13 : 12))
                                    .foregroundStyle(Theme.inkSecondary)
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 8)
                                    .background(Theme.surfaceCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }

                        Button(action: onOpenFontManager) {
                            Text(l10n.moreAndImport)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.sage)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .background(Theme.surfaceSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(Theme.borderStrong, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .paperCard(radius: Theme.radiusWidget, padding: 15)
            }
        }
    }

    // MARK: - Portrait Top Control Bar
    @ViewBuilder
    private func portraitTopBar(metrics: AdaptiveLayoutMetrics) -> some View {
        if metrics.isCompactWidth {
            // 좁은 창: 버튼 줄 / 제목 / 필사 방식 · 글꼴 / 슬라이더 줄로 나눠 쌓는다
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 8) {
                    backToLibraryButton
                    Spacer(minLength: 4)
                    pageMenu
                    overlayToggleButton
                    clearPageButton
                }

                Text("\(work.title) · \(currentPage.label)")
                    .font(.system(size: 13.5, weight: .heavy))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    writeModeCompactToggle
                    Spacer(minLength: 4)
                    topBarFontButton(maxWidth: 140)
                }

                Divider().overlay(Theme.border)

                topBarFontSizeControl(sliderWidth: nil)
                if longformStore.writeMode == .trace {
                    topBarOpacityControl(sliderWidth: nil)
                }
            }
            .paperCard(radius: Theme.radiusWidget, padding: 12)
        } else {
            VStack(spacing: 9) {
                HStack(spacing: 8) {
                    backToLibraryButton

                    Text("\(work.title) · \(currentPage.label)")
                        .font(.system(size: 13.5, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    pageMenu
                    writeModeCompactToggle
                    overlayToggleButton
                    clearPageButton
                }

                Divider().overlay(Theme.border)

                HStack(spacing: 10) {
                    topBarFontSizeControl(sliderWidth: metrics.portraitSliderWidth)

                    if longformStore.writeMode == .trace {
                        topBarOpacityControl(sliderWidth: metrics.portraitOpacitySliderWidth)
                    }

                    Spacer(minLength: 4)

                    topBarFontButton(maxWidth: metrics.isMini ? 110 : 150)
                }
            }
            .paperCard(radius: Theme.radiusWidget, padding: 13)
        }
    }

    private var backToLibraryButton: some View {
        Button {
            flushAutoSaveImmediately()
            onBackToLibrary()
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 12, weight: .bold))
                Text(l10n.t("서재", "Library"))
                    .font(.system(size: 12.5, weight: .bold))
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(Theme.inkSecondary)
        }
        .buttonStyle(.plain)
    }

    private var pageMenu: some View {
        Menu {
            ForEach(Array(work.pages.enumerated()), id: \.element.id) { idx, page in
                let done = progress?.completedPageIDs.contains(page.id) == true
                Button {
                    switchPage(to: idx)
                } label: {
                    Label(
                        "\(page.label)\(done ? " ✓" : "")",
                        systemImage: idx == pageIndex ? "checkmark" : ""
                    )
                }
            }
        } label: {
            Text("\(pageIndex + 1)/\(work.pages.count) ▾")
                .font(.system(size: 11.5, weight: .bold))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Theme.sage)
                .padding(.horizontal, 9)
                .frame(height: 30)
                .background(Theme.sageSoft)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var overlayToggleButton: some View {
        Button {
            isCompareOverlayOn.toggle()
        } label: {
            Image(systemName: isCompareOverlayOn ? "eye.fill" : "eye")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(isCompareOverlayOn ? Theme.coral : Theme.inkPrimary)
                .frame(width: 30, height: 30)
                .background(isCompareOverlayOn ? Theme.coralSoft : Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(isCompareOverlayOn ? Theme.coralBorder : Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(l10n.t("원본 겹쳐보기", "Overlay original"))
    }

    private var clearPageButton: some View {
        Button {
            clearCurrentPage()
        } label: {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .frame(width: 30, height: 30)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(l10n.t("이 페이지 지우기", "Clear this page"))
    }

    /// sliderWidth가 nil이면 줄 전체를 쓴다 (좁은 창)
    private func topBarFontSizeControl(sliderWidth: CGFloat?) -> some View {
        HStack(spacing: 4) {
            Text(l10n.fontSizeShort)
                .font(.system(size: 11.5, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .fixedSize()
            Slider(value: $store.fontSize, in: 24...56, step: 1)
                .frame(width: sliderWidth)
                .tint(Theme.sage)
            Text("\(Int(store.fontSize))pt")
                .font(.system(size: 11.5, weight: .heavy).monospacedDigit())
                .foregroundStyle(Theme.sage)
                .fixedSize()
        }
    }

    private func topBarOpacityControl(sliderWidth: CGFloat?) -> some View {
        HStack(spacing: 4) {
            Text(l10n.guideOpacityShort)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize()
            Slider(value: $store.guideOpacity, in: 0.08...0.60, step: 0.02)
                .frame(width: sliderWidth)
                .tint(Theme.sage)
            Text("\(Int(store.guideOpacity * 100))%")
                .font(.system(size: 11.5, weight: .bold).monospacedDigit())
                .foregroundStyle(Theme.inkPrimary)
                .fixedSize()
        }
    }

    private func topBarFontButton(maxWidth: CGFloat) -> some View {
        Button(action: onOpenFontManager) {
            Text("\(activeFont.displayName) ▾")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .lineLimit(1)
                .frame(maxWidth: maxWidth)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Theme.surfaceSoft)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Main Sheet (시안 A 따라쓰기 / 시안 B 보고 쓰기)
    private func practiceSheet(metrics: AdaptiveLayoutMetrics) -> some View {
        let isPortrait = metrics.usesStackedLayout

        return ScrollViewReader { scrollProxy in
            VStack(spacing: 12) {
                if !isPortrait {
                    sheetHeaderBar
                }

                if longformStore.writeMode == .copy {
                    // 시안 B: 보고 쓰기 (가로: 좌우 분할 / 세로: 상하 분할)
                    if isPortrait {
                        VStack(spacing: 10) {
                            referenceBookCard(compact: true)
                            writingCanvasArea(scrollProxy: scrollProxy, isCopyMode: true)
                        }
                    } else {
                        HStack(spacing: 14) {
                            referenceBookCard(compact: false)
                                .frame(width: metrics.isMini ? 290 : 340)
                            writingCanvasArea(scrollProxy: scrollProxy, isCopyMode: true)
                        }
                    }
                } else {
                    // 시안 A: 따라쓰기 줄노트 (추천 기본)
                    writingCanvasArea(scrollProxy: scrollProxy, isCopyMode: false)
                }

                // 하단 펜 툴바
                PenToolbarView(
                    store: store,
                    canvasController: canvasController,
                    isCompact: isPortrait,
                    onSave: isPortrait ? saveToGallerySnapshot : nil
                )
            }
            .padding(.horizontal, metrics.sheetHorizontalPadding)
            .padding(.vertical, metrics.sheetVerticalPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.surfacePaper)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var sheetHeaderBar: some View {
        HStack(spacing: 10) {
            if longformStore.writeMode == .trace {
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                        isSidebarVisible.toggle()
                    }
                } label: {
                    Image(systemName: isSidebarVisible ? "sidebar.left" : "sidebar.squares.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(isSidebarVisible ? Theme.inkSecondary : Theme.sage)
                        .frame(width: 34, height: 34)
                        .background(isSidebarVisible ? Theme.surfaceSoft : Theme.sageSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(isSidebarVisible ? Theme.border : Theme.sage, lineWidth: 1))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    flushAutoSaveImmediately()
                    onBackToLibrary()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .bold))
                        Text(l10n.t("서재", "Library"))
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundStyle(Theme.inkPrimary)
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text("\(work.title) — \(currentPage.label)")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(1)

                    Text(longformStore.writeMode == .trace
                         ? l10n.t("따라쓰기 모드", "Trace Mode")
                         : l10n.t("\(pageIndex + 1) / \(work.pages.count) · 보고 쓰기", "\(pageIndex + 1) / \(work.pages.count) · Copy Mode"))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.sage)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Theme.sageSoft)
                        .clipShape(Capsule())
                }

                Text(headerSubtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            HStack(spacing: 7) {
                if longformStore.writeMode == .copy {
                    writeModeCompactToggle
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        isCompareOverlayOn.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: isCompareOverlayOn ? "eye.fill" : "eye")
                            .font(.system(size: 11.5, weight: .bold))
                        Text(isCompareOverlayOn ? l10n.overlayOn : l10n.overlayOff)
                            .font(.system(size: 12, weight: .bold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .foregroundStyle(isCompareOverlayOn ? Theme.coral : Theme.inkPrimary)
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(isCompareOverlayOn ? Theme.coralSoft : Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isCompareOverlayOn ? Theme.coralBorder : Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    clearCurrentPage()
                } label: {
                    Text(l10n.t("이 페이지 지우기", "Clear Page"))
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: saveToGallerySnapshot) {
                    Text(l10n.saveShort)
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(Theme.surfacePaper)
                        .padding(.horizontal, 13)
                        .frame(height: 34)
                        .background(Theme.sage)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 10)
        .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }
    }

    private var headerSubtitle: String {
        if longformStore.writeMode == .copy {
            return l10n.t(
                "왼쪽 원문을 보며 가이드 없이 내 힘으로 써보세요 · 다 쓴 뒤 ‘원본 겹쳐보기’로 균형 점검 가능",
                "Write freely from the passage without trace guides · toggle Overlay Guide anytime"
            )
        }
        if let savedAt = longformStore.lastAutoSavedAt {
            let timeStr = savedAt.formatted(date: .omitted, time: .shortened)
            return l10n.t(
                "원문이 한 줄씩 쭉 이어집니다 · 자동 임시저장됨 (\(timeStr))",
                "Continuous lines without repetition · Auto-saved (\(timeStr))"
            )
        }
        return l10n.t(
            "원문이 한 줄씩 이어집니다 · 펜슬로 쓰고 손가락으로 위·아래 스크롤하세요",
            "Continuous lines · Write with Pencil and scroll with one finger"
        )
    }

    // MARK: - 시안 B 좌측/상단 원문 책 페이지 카드
    private func referenceBookCard(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(l10n.t("원문 보기 · \(currentPage.label)", "Passage · \(currentPage.label)"))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.butterInk)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.butter)
                    .clipShape(Capsule())
                Spacer()
                Text(l10n.t("줄 탭하여 강조", "Tap line to mark"))
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSubtle)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(currentPage.lines.enumerated()), id: \.offset) { idx, line in
                        let isActive = idx == activeReferenceLineIndex
                        Button {
                            activeReferenceLineIndex = idx
                        } label: {
                            Text(line)
                                .font(fontManager.swiftUIFont(for: activeFont, size: compact ? 16 : 19))
                                .foregroundStyle(isActive ? Theme.inkPrimary : Theme.inkSecondary)
                                .lineSpacing(6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(isActive ? Theme.butter : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(maxHeight: compact ? 130 : .infinity)

            if !compact {
                Divider().overlay(Theme.border)

                HStack {
                    Button(action: onOpenFontManager) {
                        Text("\(activeFont.displayName) · \(Int(store.fontSize))pt")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.sage)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Theme.sageSoft)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text("\(pageIndex + 1) / \(work.pages.count)")
                        .font(.system(size: 11.5, weight: .bold).monospacedDigit())
                        .foregroundStyle(Theme.inkSecondary)
                }

                HStack {
                    Button {
                        if pageIndex > 0 { switchPage(to: pageIndex - 1) }
                    } label: {
                        Text(l10n.t("← 이전", "← Prev"))
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(pageIndex > 0 ? Theme.inkPrimary : Theme.inkSubtle)
                            .padding(.horizontal, 10)
                            .frame(height: 30)
                            .background(Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(pageIndex == 0)

                    Spacer()

                    Button {
                        if pageIndex + 1 < work.pages.count {
                            switchPage(to: pageIndex + 1)
                        } else {
                            flushAutoSaveImmediately()
                            isShowingCompletedSheet = true
                        }
                    } label: {
                        Text(pageIndex + 1 < work.pages.count
                             ? l10n.t("다음 →", "Next →")
                             : l10n.t("완주 보기 →", "Finish →"))
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(Theme.surfacePaper)
                            .padding(.horizontal, 11)
                            .frame(height: 30)
                            .background(Theme.sage)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(compact ? 13 : 18)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    // MARK: - 연속 필사 줄노트 + PencilCanvasView + 하단 문단 이동 바
    private func writingCanvasArea(scrollProxy: ScrollViewProxy, isCopyMode: Bool) -> some View {
        GeometryReader { canvasGeo in
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 0) {
                    LongformPaperOverlay(
                        page: currentPage,
                        language: work.language,
                        font: activeFont,
                        fontManager: fontManager,
                        fontSize: store.fontSize,
                        guideOpacity: store.guideOpacity,
                        isCopyMode: isCopyMode,
                        isCompareOverlayOn: isCompareOverlayOn,
                        availableWidth: canvasGeo.size.width,
                        l10n: l10n
                    )
                    .id("longform-top")
                    .frame(minHeight: max(360, canvasGeo.size.height - 96), alignment: .topLeading)
                    .overlay {
                        PencilCanvasView(
                            controller: canvasController,
                            toolType: store.selectedTool,
                            inkColor: store.selectedInkColor,
                            strokeWidth: store.selectedStrokeWidth,
                            isPencilOnly: store.isPencilOnly,
                            onPencilAction: { action in
                                switch action {
                                case .switchEraser:
                                    store.toggleEraserForPencilTap()
                                case .switchPrevious:
                                    store.togglePreviousToolForPencilTap()
                                case .showColorPalette:
                                    store.cycleInkColorForPencilTap()
                                case .ignore:
                                    break
                                default:
                                    store.toggleEraserForPencilTap()
                                }
                            },
                            onDrawingChanged: { _ in
                                scheduleAutoSave()
                            }
                        )
                    }

                    // 하단 자연스러운 문단 이동 바
                    longformFinishBar(scrollProxy: scrollProxy)
                        .padding(.top, 14)
                        .padding(.bottom, 12)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func longformFinishBar(scrollProxy: ScrollViewProxy) -> some View {
        let hasPrev = pageIndex > 0
        let hasNext = pageIndex + 1 < work.pages.count

        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.t("\(currentPage.label) 필사를 마치셨나요?", "Finished \(currentPage.label)?"))
                        .font(.system(size: 13.5, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.t("다음 페이지로 넘어가면 현재 필기가 자동 보관됩니다", "Your handwriting is auto-saved as you move between pages"))
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer(minLength: 8)
                finishBarButtons(hasPrev: hasPrev, hasNext: hasNext, scrollProxy: scrollProxy)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(l10n.t("\(currentPage.label) 필사를 마치셨나요?", "Finished \(currentPage.label)?"))
                    .font(.system(size: 13.5, weight: .heavy))
                    .foregroundStyle(Theme.inkPrimary)
                finishBarButtons(hasPrev: hasPrev, hasNext: hasNext, scrollProxy: scrollProxy)
            }

            // 좁은 창: 이전 · 다음 버튼을 위아래로
            VStack(alignment: .leading, spacing: 10) {
                Text(l10n.t("\(currentPage.label) 필사를 마치셨나요?", "Finished \(currentPage.label)?"))
                    .font(.system(size: 13.5, weight: .heavy))
                    .foregroundStyle(Theme.inkPrimary)
                finishBarButtons(hasPrev: hasPrev, hasNext: hasNext, scrollProxy: scrollProxy, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func finishBarButtons(hasPrev: Bool, hasNext: Bool, scrollProxy: ScrollViewProxy, vertical: Bool = false) -> some View {
        let layout = vertical
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            if hasPrev {
                Button {
                    switchPage(to: pageIndex - 1)
                    withAnimation { scrollProxy.scrollTo("longform-top", anchor: .top) }
                } label: {
                    Text("← \(work.pages[pageIndex - 1].label)")
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            Button {
                if hasNext {
                    switchPage(to: pageIndex + 1)
                    withAnimation { scrollProxy.scrollTo("longform-top", anchor: .top) }
                } else {
                    flushAutoSaveImmediately()
                    isShowingCompletedSheet = true
                }
            } label: {
                Text(hasNext
                     ? l10n.t("\(work.pages[pageIndex + 1].label) 이어서 쓰기 →", "Continue to \(work.pages[pageIndex + 1].label) →")
                     : l10n.t("완주 작품 모아보기 →", "View Completed Book →"))
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .foregroundStyle(Theme.surfacePaper)
                    .padding(.horizontal, 15)
                    .frame(height: 34)
                    .background(Theme.sage)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Controls & Helpers
    private var writeModeToggle: some View {
        HStack(spacing: 6) {
            ForEach(LongformWriteMode.allCases) { mode in
                let active = longformStore.writeMode == mode
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        longformStore.writeMode = mode
                    }
                } label: {
                    Text(mode == .trace ? l10n.t("따라쓰기", "Trace") : l10n.t("보고 쓰기", "Copy"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(active ? Theme.sageSoft : Theme.surfaceSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(active ? Theme.sage : Theme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var writeModeCompactToggle: some View {
        HStack(spacing: 3) {
            ForEach(LongformWriteMode.allCases) { mode in
                let active = longformStore.writeMode == mode
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        longformStore.writeMode = mode
                    }
                } label: {
                    Text(mode == .trace ? l10n.t("따라쓰기", "Trace") : l10n.t("보고 쓰기", "Copy"))
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(active ? Theme.surfacePaper : Theme.inkSecondary)
                        .padding(.horizontal, 9)
                        .frame(height: 26)
                        .background(active ? Theme.sage : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func stepButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .frame(width: 26, height: 26)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func shortFontLabel(_ name: String) -> String {
        if let first = name.split(separator: " ").first, name.count > 9 {
            return String(first)
        }
        return name
    }

    // MARK: - Persistence & Page Switching
    private func loadCurrentPageDrawing() {
        let saved = longformStore.loadDrawing(workID: work.id, pageID: currentPage.id)
        // 다음 런루프에서 PKCanvasView가 붙은 뒤 안정적으로 주입
        Task { @MainActor in
            canvasController.loadDrawing(saved)
        }
    }

    private func scheduleAutoSave() {
        autoSaveTask?.cancel()
        autoSaveTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 650_000_000)
            guard !Task.isCancelled else { return }
            flushAutoSaveImmediately()
        }
    }

    private func flushAutoSaveImmediately() {
        autoSaveTask?.cancel()
        let drawing = canvasController.currentDrawing
        let snap = drawing.strokes.isEmpty ? nil : canvasController.renderSnapshotImage()
        longformStore.savePageState(
            work: work,
            pageIndex: pageIndex,
            drawing: drawing,
            snapshotImage: snap,
            fontName: activeFont.displayName
        )
    }

    private func switchPage(to newIndex: Int) {
        guard work.pages.indices.contains(newIndex), newIndex != pageIndex else { return }
        flushAutoSaveImmediately()
        longformStore.activePageIndex = newIndex
    }

    private func clearCurrentPage() {
        canvasController.clear()
        longformStore.clearPageState(work: work, pageIndex: pageIndex, fontName: activeFont.displayName)
    }

    private func saveToGallerySnapshot() {
        flushAutoSaveImmediately()
        if let image = canvasController.renderSnapshotImage() {
            // 연습 기록 갤러리에도 남김
            let prevItem = store.currentItem
            store.currentItem = PracticeItem(
                id: "\(work.id)-\(currentPage.id)",
                title: "\(work.title) · \(currentPage.label)",
                text: currentPage.previewLine,
                focusCharacters: [],
                category: .sentences,
                subtitle: work.author,
                recommendedPaper: .linedOnly,
                language: work.language
            )
            store.savePracticeRecord(image: image, fontName: activeFont.displayName)
            store.currentItem = prevItem
        }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            saveToastVisible = true
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            withAnimation { saveToastVisible = false }
        }
    }
}

/// 긴 글 연속 줄노트 / 영어 4선 가이드 렌더러 (같은 문장 반복 없이 원문을 행마다 1회씩 자연스럽게 배치)
struct LongformPaperOverlay: View {
    let page: LongformPage
    let language: PracticeLanguage
    let font: PracticeFont
    @ObservedObject var fontManager: FontManager
    let fontSize: Double
    let guideOpacity: Double
    let isCopyMode: Bool
    let isCompareOverlayOn: Bool
    let availableWidth: CGFloat
    let l10n: L10n

    private var wrappedLines: [String] {
        let usableWidth = max(220, availableWidth - 44)
        var output: [String] = []
        for rawLine in page.lines {
            let pieces = PaperPaginationHelper.wrapText(
                rawLine,
                postScriptName: font.postScriptName,
                fontSize: CGFloat(fontSize),
                maxWidth: usableWidth
            )
            output.append(contentsOf: pieces)
        }
        // 보고 쓰기 모드에서는 여유 빈 줄 2줄 추가
        if isCopyMode {
            output.append("")
            output.append("")
        }
        return output
    }

    var body: some View {
        let lines = wrappedLines
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(isCopyMode
                     ? l10n.t("내 필사 노트 (가이드 숨김 · 기준선만 표시)", "Free Writing Sheet (Guides Hidden)")
                     : l10n.t("\(page.label) · 총 \(lines.count)행 (줄마다 원문이 1회씩 이어집니다)", "\(page.label) · \(lines.count) lines"))
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(Theme.inkSubtle)
                Spacer()
                if language == .english {
                    Text(l10n.t("4선 영어 가이드", "4-Line Guide"))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.sage)
                }
            }
            .padding(.bottom, 6)

            VStack(spacing: language == .english ? 12 : 10) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, lineText in
                    let showGuide = !isCopyMode || isCompareOverlayOn
                    let effectiveOpacity = isCompareOverlayOn ? 0.55 : (showGuide ? guideOpacity : 0.0)
                    let guideColor = isCompareOverlayOn ? Theme.coral : Theme.inkPrimary

                    if language == .english {
                        englishFourLineRow(text: lineText, opacity: effectiveOpacity, color: guideColor)
                    } else {
                        koreanRuledRow(text: lineText, opacity: effectiveOpacity, color: guideColor)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func koreanRuledRow(text: String, opacity: Double, color: Color) -> some View {
        let rowHeight = max(66, CGFloat(fontSize) * 1.92)
        return ZStack(alignment: .bottomLeading) {
            VStack(spacing: 0) {
                Spacer()
                Rectangle()
                    .fill(Theme.ruleMid)
                    .frame(height: 1)
                Spacer()
                Rectangle()
                    .fill(Theme.ruleLine)
                    .frame(height: 1.5)
            }

            if opacity > 0.01 && !text.isEmpty {
                Text(text)
                    .font(fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)))
                    .foregroundStyle(color.opacity(opacity))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.bottom, max(8, CGFloat(fontSize) * 0.24))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: rowHeight)
    }

    private func englishFourLineRow(text: String, opacity: Double, color: Color) -> some View {
        let rowHeight = max(78, CGFloat(fontSize) * 2.15)
        let topPad = rowHeight * 0.12
        let usable = rowHeight - topPad * 2
        let ascY = topPad
        let xHeightY = topPad + usable * 0.34
        let baseY = topPad + usable * 0.72
        let descY = topPad + usable * 0.96

        return ZStack(alignment: .topLeading) {
            Canvas { ctx, size in
                let w = size.width
                // Ascender (연한 실선)
                var ascPath = Path()
                ascPath.move(to: CGPoint(x: 0, y: ascY))
                ascPath.addLine(to: CGPoint(x: w, y: ascY))
                ctx.stroke(ascPath, with: .color(Theme.ruleMid), lineWidth: 1)

                // x-height (점선)
                var xPath = Path()
                xPath.move(to: CGPoint(x: 0, y: xHeightY))
                xPath.addLine(to: CGPoint(x: w, y: xHeightY))
                ctx.stroke(xPath, with: .color(Theme.sage.opacity(0.45)), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))

                // Baseline (선명한 실선)
                var basePath = Path()
                basePath.move(to: CGPoint(x: 0, y: baseY))
                basePath.addLine(to: CGPoint(x: w, y: baseY))
                ctx.stroke(basePath, with: .color(Theme.sage.opacity(0.75)), lineWidth: 1.4)

                // Descender (연한 실선)
                var descPath = Path()
                descPath.move(to: CGPoint(x: 0, y: descY))
                descPath.addLine(to: CGPoint(x: w, y: descY))
                ctx.stroke(descPath, with: .color(Theme.ruleMid), lineWidth: 1)
            }

            if opacity > 0.01 && !text.isEmpty {
                Text(text)
                    .font(fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)))
                    .foregroundStyle(color.opacity(opacity))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .offset(y: max(2, baseY - CGFloat(fontSize) * 0.92))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: rowHeight)
    }
}
