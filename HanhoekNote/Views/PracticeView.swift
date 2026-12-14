import SwiftUI

/// 02, 03, 04, 08 통합 연습 화면 (한국어 원고지/줄노트 + 영어 4선 가이드 자동 전환)
/// - 플로팅 ▲/▼ 제거로 100% 깨끗한 필기 영역 확보
/// - Apple Pencil 필기 + 손가락 세로 스크롤 동시 지원
/// - 시트 맨 아래 자연스러운 마무리 바 (맨 위로 ↑ / 기록 저장 / 다음 문장 연습 →)
/// - 예외 처리: 펜슬+터치(손가락 필기) 모드일 때만 하단 툴바에 ▲/▼ 스크롤 보조 버튼 표시
struct PracticeView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @StateObject private var canvasController = CanvasController()

    var onGoHome: () -> Void
    var onOpenSentencePicker: () -> Void
    var onOpenFontManager: () -> Void

    @State private var saveToastVisible = false
    @State private var isSidebarVisible = true
    @State private var activeSectionIndex = 0

    private var l10n: L10n { store.l10n }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: store.practiceLanguage) }

    private var totalSections: Int {
        PaperPaginationHelper.sectionCount(for: store.paperMode)
    }

    var body: some View {
        GeometryReader { geo in
            let metrics = AdaptiveLayoutMetrics(size: geo.size)
            let isPortrait = metrics.usesStackedLayout

            ZStack(alignment: .top) {
                Theme.bgLinen.ignoresSafeArea()

                // 세로(상단 바) ↔ 가로(사이드바) 배치를 AnyLayout으로 바꾼다.
                // 연습지(practiceSheet)가 같은 자리에 남아 있어야 회전 · 창 크기 변경 때
                // 필기 캔버스가 다시 만들어지지 않고 쓰던 획과 실행 취소 기록이 그대로 남는다.
                let rootLayout = isPortrait
                    ? AnyLayout(VStackLayout(spacing: metrics.splitSpacing))
                    : AnyLayout(HStackLayout(spacing: metrics.splitSpacing))

                rootLayout {
                    if isPortrait {
                        PortraitTopControlBar(
                            store: store,
                            fontManager: fontManager,
                            metrics: metrics,
                            onGoHome: onGoHome,
                            onOpenSentencePicker: onOpenSentencePicker,
                            onOpenFontManager: onOpenFontManager,
                            onClearCanvas: { canvasController.clear() }
                        )
                    } else if isSidebarVisible {
                        PracticeSidebarWidgets(
                            store: store,
                            fontManager: fontManager,
                            onGoHome: onGoHome,
                            onOpenSentencePicker: onOpenSentencePicker,
                            onOpenFontManager: onOpenFontManager
                        )
                        .frame(width: metrics.practiceSidebarWidth)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                    }

                    practiceSheet(metrics: metrics)
                }
                .padding(metrics.outerPadding)

                // 저장 완료 토스트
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
        .onChange(of: store.currentItem.id) { _, _ in
            activeSectionIndex = 0
            canvasController.clear()
        }
        .onChange(of: store.paperMode) { _, _ in
            activeSectionIndex = 0
            canvasController.clear()
        }
        .onChange(of: store.practiceLanguage) { _, _ in
            activeSectionIndex = 0
            canvasController.clear()
        }
    }

    private func practiceSheet(metrics: AdaptiveLayoutMetrics) -> some View {
        let isPortrait = metrics.usesStackedLayout

        return ScrollViewReader { scrollProxy in
            VStack(spacing: 12) {
                if !isPortrait {
                    // 가로 전용 시트 헤더
                    HStack(spacing: 10) {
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
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(isSidebarVisible ? Theme.border : Theme.sage, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isSidebarVisible ? l10n.t("설정 패널 접기", "Hide sidebar") : l10n.t("설정 패널 열기", "Show sidebar"))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(l10n.sheetTitle(for: store.paperMode, practiceLanguage: store.practiceLanguage))
                                .font(.system(size: 15, weight: .heavy))
                                .foregroundStyle(Theme.inkPrimary)
                                .lineLimit(1)
                            Text(sheetSubtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.inkSecondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 6)

                        HStack(spacing: 7) {
                            Button {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    store.isCompareOverlayOn.toggle()
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: store.isCompareOverlayOn ? "eye.fill" : "eye")
                                        .font(.system(size: 12, weight: .bold))
                                    Text(store.isCompareOverlayOn ? l10n.overlayOn : l10n.overlayOff)
                                        .font(.system(size: 12, weight: .bold))
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                }
                                .foregroundStyle(store.isCompareOverlayOn ? Theme.coral : Theme.inkPrimary)
                                .padding(.horizontal, 11)
                                .frame(height: 34)
                                .background(store.isCompareOverlayOn ? Theme.coralSoft : Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(store.isCompareOverlayOn ? Theme.coralBorder : Theme.borderStrong, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)

                            Button {
                                canvasController.clear()
                            } label: {
                                Text(l10n.clearCanvas)
                                    .font(.system(size: 12, weight: .bold))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(Theme.inkPrimary)
                                    .padding(.horizontal, 11)
                                    .frame(height: 34)
                                    .background(Theme.surfaceCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                            }
                            .buttonStyle(.plain)

                            Button(action: handleSaveSnapshot) {
                                Text(l10n.saveRecord)
                                    .font(.system(size: 12, weight: .bold))
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(Theme.surfacePaper)
                                    .padding(.horizontal, 12)
                                    .frame(height: 34)
                                    .background(Theme.sage)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 10)
                    .overlay(alignment: .bottom) {
                        Divider().overlay(Theme.border)
                    }
                }

                // 100% 개방된 스크롤 연습 영역 + 시트 맨 아래 마무리 바 (플로팅 버튼 제거!)
                GeometryReader { canvasGeo in
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 0) {
                            PaperGuideOverlay(
                                item: store.currentItem,
                                paperMode: store.paperMode,
                                guideFlowMode: store.guideFlowMode,
                                font: activeFont,
                                fontManager: fontManager,
                                fontSize: store.fontSize,
                                guideOpacity: store.guideOpacity,
                                isCompareOverlayOn: store.isCompareOverlayOn,
                                availableWidth: canvasGeo.size.width,
                                l10n: l10n
                            )
                            .frame(minHeight: max(320, canvasGeo.size.height - 96), alignment: .topLeading)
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
                                    }
                                )
                            }

                            // 마지막 줄 아래 자연스럽게 붙어 있는 시트 끝 마무리 바
                            sheetFinishBar(proxy: scrollProxy)
                                .padding(.top, 12)
                                .padding(.bottom, 12)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // 하단 통합 Apple Pencil 툴바 (펜슬+터치 모드일 때만 ▲/▼ 자동 노출)
                PenToolbarView(
                    store: store,
                    canvasController: canvasController,
                    isCompact: isPortrait,
                    onScrollUp: {
                        let target = max(0, activeSectionIndex - 1)
                        activeSectionIndex = target
                        withAnimation(.easeInOut(duration: 0.28)) {
                            scrollProxy.scrollTo("section-\(target)", anchor: .top)
                        }
                    },
                    onScrollDown: {
                        let target = min(totalSections - 1, activeSectionIndex + 1)
                        activeSectionIndex = target
                        withAnimation(.easeInOut(duration: 0.28)) {
                            scrollProxy.scrollTo("section-\(target)", anchor: .top)
                        }
                    },
                    onSave: isPortrait ? handleSaveSnapshot : nil
                )
            }
            .padding(.horizontal, metrics.sheetHorizontalPadding)
            .padding(.vertical, metrics.sheetVerticalPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.surfacePaper)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous)
                    .stroke(Theme.border, lineWidth: 1)
            )
        }
    }

    private var sheetSubtitle: String {
        if !isSidebarVisible {
            return "\(store.currentItem.text) · \(Int(store.fontSize))pt"
        }
        if store.practiceLanguage == .english && store.paperMode != .blank {
            return l10n.englishFourLineLegend
        }
        return store.isPencilOnly ? l10n.pencilScrollHintKo : store.currentItem.subtitle
    }

    /// 마지막 줄 아래에 정갈하게 붙어 있는 마무리 바
    private func sheetFinishBar(proxy: ScrollViewProxy) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(l10n.finishTitle)
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.finishSub)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer(minLength: 8)
                finishActionButtons(proxy: proxy)
            }

            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.finishTitle)
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.finishSubCompact)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.inkSecondary)
                }
                finishActionButtons(proxy: proxy)
            }

            // 좁은 창: 버튼을 두 줄로
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.finishTitle)
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.finishSubCompact)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        scrollTopButton(proxy: proxy)
                        saveRecordButton
                    }
                    nextPromptButton(proxy: proxy)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.border, lineWidth: 1)
        )
    }

    private func finishActionButtons(proxy: ScrollViewProxy) -> some View {
        HStack(spacing: 8) {
            scrollTopButton(proxy: proxy)
            saveRecordButton
            nextPromptButton(proxy: proxy)
        }
    }

    private func scrollTopButton(proxy: ScrollViewProxy) -> some View {
        Button {
            activeSectionIndex = 0
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo("section-0", anchor: .top)
            }
        } label: {
            Text(l10n.scrollToTop)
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

    private var saveRecordButton: some View {
        Button(action: handleSaveSnapshot) {
            Text(l10n.saveRecord)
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

    private func nextPromptButton(proxy: ScrollViewProxy) -> some View {
        Button {
            store.moveToNextPracticeItem()
            activeSectionIndex = 0
            withAnimation(.easeInOut(duration: 0.28)) {
                proxy.scrollTo("section-0", anchor: .top)
            }
        } label: {
            Text(l10n.nextPrompt)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.surfacePaper)
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Theme.sage)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func handleSaveSnapshot() {
        guard let image = canvasController.renderSnapshotImage() else { return }
        store.savePracticeRecord(image: image, fontName: activeFont.displayName)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            saveToastVisible = true
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation {
                saveToastVisible = false
            }
        }
    }
}
