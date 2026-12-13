import SwiftUI

/// 문장 카드 안에서는 텍스트로, 독립된 문장 영역에서는 원문 링크로 표시한다.
struct PracticeAttributionView: View {
    let source: PracticeSource
    var isLink: Bool = false

    var body: some View {
        Group {
            if isLink, let url = source.url {
                Link(destination: url) {
                    Text(source.attribution)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Open source reference")
            } else {
                Text(source.attribution)
            }
        }
        .font(.system(size: 12))
        .foregroundStyle(Theme.inkSecondary)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// 공용 연습 언어 전환 세그먼트 (한글 연습 | English)
struct PracticeLanguageSwitcher: View {
    @ObservedObject var store: PracticeStore
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            langButton(lang: .korean, label: compact ? "한글" : store.l10n.practiceKoreanLabel)
            langButton(lang: .english, label: compact ? "EN" : store.l10n.practiceEnglishLabel)
        }
        .padding(3)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous)
                .stroke(Theme.border, lineWidth: 1)
        )
    }

    private func langButton(lang: PracticeLanguage, label: String) -> some View {
        let active = store.practiceLanguage == lang
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                store.switchPracticeLanguage(lang)
            }
        } label: {
            Text(label)
                .font(.system(size: compact ? 11 : 12, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(active ? Theme.surfacePaper : Theme.inkSecondary)
                .padding(.horizontal, compact ? 9 : 12)
                .frame(maxWidth: compact ? nil : .infinity)
                .frame(height: compact ? 26 : 30)
                .background(active ? Theme.sage : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: compact ? 7 : 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// 가로 화면 좌측 위젯 사이드바 (시안 4+9 조합 + 한/영 연습 전환 + 옵션 B 글꼴 위젯)
struct PracticeSidebarWidgets: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    var onGoHome: () -> Void
    var onOpenSentencePicker: () -> Void
    var onOpenFontManager: () -> Void

    private var l10n: L10n { store.l10n }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: store.practiceLanguage) }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 12) {
                // 0. 연습 언어 전환 (한글 연습 | English)
                PracticeLanguageSwitcher(store: store, compact: false)

                // 1. 문장 카드
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Button(action: onGoHome) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 11, weight: .bold))
                                Text(l10n.backToHome)
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundStyle(Theme.inkSecondary)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Text(l10n.itemBadgeLabel(store.currentItem))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.butterInk)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Theme.butter)
                            .clipShape(Capsule())
                    }

                    Text(store.currentItem.text)
                        .font(fontManager.swiftUIFont(for: activeFont, size: store.practiceLanguage == .english ? 19 : 17))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if let source = store.currentItem.source {
                        PracticeAttributionView(source: source, isLink: true)
                    }

                    Button(action: onOpenSentencePicker) {
                        HStack {
                            Text(l10n.changeSentenceHint)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Theme.inkSecondary)
                            Spacer()
                            Text(l10n.changeSentenceCTA)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.sage)
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .background(Theme.surfaceSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(Theme.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .paperCard(radius: Theme.radiusWidget, padding: 16)

                // 2. 글씨 크기 & 가이드 투명도 슬라이더 위젯
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(l10n.fontSize)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)
                        Spacer()
                        HStack(spacing: 7) {
                            stepButton(symbol: "-") {
                                store.fontSize = max(24, store.fontSize - 2)
                            }
                            Text("\(Int(store.fontSize))pt")
                                .font(.system(size: 19, weight: .heavy).monospacedDigit())
                                .foregroundStyle(Theme.sage)
                                .frame(minWidth: 48)
                            stepButton(symbol: "+") {
                                store.fontSize = min(64, store.fontSize + 2)
                            }
                        }
                    }

                    Slider(value: $store.fontSize, in: 24...64, step: 1)
                        .tint(Theme.sage)

                    HStack {
                        Text(l10n.guideOpacity)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                        Text("\(Int(store.guideOpacity * 100))%")
                            .font(.system(size: 13, weight: .bold).monospacedDigit())
                            .foregroundStyle(Theme.inkPrimary)
                    }

                    Slider(value: $store.guideOpacity, in: 0.08...0.60, step: 0.02)
                        .tint(Theme.sage)
                }
                .paperCard(radius: Theme.radiusWidget, padding: 16)

                // 3. 연습지 구성 · 가이드 흐름 · 빠른 폰트 선택
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(l10n.paperLayout)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                            ForEach(PaperLayoutMode.allCases) { mode in
                                let active = store.paperMode == mode
                                Button {
                                    store.paperMode = mode
                                } label: {
                                    Text(l10n.paperModeName(mode, practiceLanguage: store.practiceLanguage))
                                        .font(.system(size: 12, weight: .bold))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                        .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 8)
                                        .background(active ? Theme.sageSoft : Theme.surfaceSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous)
                                                .stroke(active ? Theme.sage : Theme.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        Text(l10n.guideFlow)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)

                        HStack(spacing: 8) {
                            ForEach(GuideFlowMode.allCases) { flow in
                                let active = store.guideFlowMode == flow
                                Button {
                                    store.guideFlowMode = flow
                                } label: {
                                    Text(l10n.guideFlowName(flow))
                                        .font(.system(size: 12, weight: .bold))
                                        .lineLimit(1)
                                        .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(active ? Theme.sageSoft : Theme.surfaceSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous)
                                                .stroke(active ? Theme.sage : Theme.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // 옵션 B: 현재 글꼴 프리뷰 카드 + 2×2 퀵 후보 칩 (+ 더보기 · 추가)
                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text(l10n.practiceFont)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.inkPrimary)
                            Spacer()
                            Text(l10n.fontCountBadge(fontManager.allFonts(for: store.practiceLanguage).count))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.inkSubtle)
                        }

                        // 현재 선택한 글꼴 프리뷰 선택기 (탭하면 전체 글꼴 관리 시트)
                        Button(action: onOpenFontManager) {
                            VStack(alignment: .leading, spacing: 7) {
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

                                Text(store.currentItem.text)
                                    .font(fontManager.swiftUIFont(for: activeFont, size: store.practiceLanguage == .english ? 21 : 19))
                                    .foregroundStyle(Theme.inkPrimary)
                                    .lineLimit(1)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(12)
                            .background(Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(Theme.sage, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)

                        // 나머지 후보 최대 3개 (최근 사용 우선) + '+ 더보기 · 추가' 2×2 퀵 칩
                        let otherFonts = fontManager.quickSwitchCandidates(for: store.practiceLanguage)
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                            ForEach(otherFonts) { font in
                                Button {
                                    fontManager.selectFont(font, for: store.practiceLanguage)
                                } label: {
                                    Text(shortFontLabel(font.displayName))
                                        .font(fontManager.swiftUIFont(for: font, size: store.practiceLanguage == .english ? 14 : 12))
                                        .foregroundStyle(Theme.inkSecondary)
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 9)
                                        .background(Theme.surfaceCard)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(Theme.border, lineWidth: 1)
                                        )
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
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 9)
                                    .background(Theme.surfaceSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(Theme.borderStrong, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .paperCard(radius: Theme.radiusWidget, padding: 16)
            }
        }
    }

    private func shortFontLabel(_ name: String) -> String {
        if let firstWord = name.split(separator: " ").first, name.count > 9 {
            return String(firstWord)
        }
        return name
    }

    private func stepButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .frame(width: 26, height: 26)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Theme.borderStrong, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

/// 세로(Portrait) · 좁은 창 화면 상단 퀵 컨트롤 바
/// - 넓은 폭: 2줄 (문장 · 버튼 / 크기 · 투명도 · 연습지 · 글꼴)
/// - 좁은 폭(Slide Over · 1/3 Split View): 버튼 · 문장 · 슬라이더 · 메뉴를 줄마다 나눠 쌓는다
struct PortraitTopControlBar: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    let metrics: AdaptiveLayoutMetrics
    var onGoHome: () -> Void
    var onOpenSentencePicker: () -> Void
    var onOpenFontManager: () -> Void
    var onClearCanvas: () -> Void

    private var l10n: L10n { store.l10n }
    private var activeFont: PracticeFont { fontManager.selectedFont(for: store.practiceLanguage) }

    var body: some View {
        Group {
            if metrics.isCompactWidth {
                compactBody
            } else {
                regularBody
            }
        }
        .paperCard(radius: Theme.radiusWidget, padding: metrics.isCompactWidth ? 12 : 14)
    }

    private var regularBody: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                backButton
                PracticeLanguageSwitcher(store: store, compact: true)
                titleBlock
                Spacer(minLength: 4)
                editButton
                overlayButton(iconOnly: false)
                clearButton
            }

            Divider().overlay(Theme.border)

            HStack(spacing: metrics.isMini ? 8 : 12) {
                fontSizeControl
                opacityControl
                Spacer(minLength: 4)
                paperMenu
                fontButton(maxWidth: metrics.isMini ? 104 : 150)
            }
        }
    }

    private var compactBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                backButton
                PracticeLanguageSwitcher(store: store, compact: true)
                    .fixedSize()
                Spacer(minLength: 4)
                editButton
                overlayButton(iconOnly: true)
                clearButton
            }

            titleBlock

            Divider().overlay(Theme.border)

            fontSizeControl
            opacityControl

            HStack(spacing: 8) {
                paperMenu
                fontButton(maxWidth: .infinity)
            }
        }
    }

    private var backButton: some View {
        Button(action: onGoHome) {
            HStack(spacing: 3) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 12, weight: .bold))
                Text(l10n.backShort)
                    .font(.system(size: 13, weight: .bold))
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(Theme.inkSecondary)
        }
        .buttonStyle(.plain)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(store.currentItem.text)
                .font(.system(size: 13.5, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .lineLimit(metrics.isCompactWidth ? 2 : 1)
            if let source = store.currentItem.source {
                PracticeAttributionView(source: source, isLink: true)
            }
        }
    }

    private var editButton: some View {
        Button(action: onOpenSentencePicker) {
            Text(l10n.editPromptShort)
                .font(.system(size: 11.5, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.inkPrimary)
                .padding(.horizontal, 9)
                .frame(height: 30)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func overlayButton(iconOnly: Bool) -> some View {
        Button {
            store.isCompareOverlayOn.toggle()
        } label: {
            Group {
                if iconOnly {
                    Image(systemName: store.isCompareOverlayOn ? "eye.fill" : "eye")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 30, height: 30)
                } else {
                    Text(store.isCompareOverlayOn ? l10n.overlayOn : l10n.overlayOff)
                        .font(.system(size: 11.5, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 9)
                        .frame(height: 30)
                }
            }
            .foregroundStyle(store.isCompareOverlayOn ? Theme.coral : Theme.inkPrimary)
            .background(store.isCompareOverlayOn ? Theme.coralSoft : Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(store.isCompareOverlayOn ? Theme.coralBorder : Theme.borderStrong, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isCompareOverlayOn ? l10n.overlayOn : l10n.overlayOff)
    }

    private var clearButton: some View {
        Button(action: onClearCanvas) {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .frame(width: 30, height: 30)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(l10n.clearCanvas)
    }

    /// 좁은 폭에서는 슬라이더가 줄 전체를 쓴다
    private var fontSizeControl: some View {
        HStack(spacing: 5) {
            Text(l10n.fontSizeShort)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .fixedSize()
            Slider(value: $store.fontSize, in: 24...64, step: 1)
                .frame(width: metrics.isCompactWidth ? nil : metrics.portraitSliderWidth)
                .tint(Theme.sage)
            Text("\(Int(store.fontSize))pt")
                .font(.system(size: 12, weight: .heavy).monospacedDigit())
                .foregroundStyle(Theme.sage)
                .fixedSize()
        }
    }

    private var opacityControl: some View {
        HStack(spacing: 5) {
            Text(l10n.guideOpacityShort)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize()
            Slider(value: $store.guideOpacity, in: 0.08...0.60, step: 0.02)
                .frame(width: metrics.isCompactWidth ? nil : metrics.portraitOpacitySliderWidth)
                .tint(Theme.sage)
            Text("\(Int(store.guideOpacity * 100))%")
                .font(.system(size: 12, weight: .bold).monospacedDigit())
                .foregroundStyle(Theme.inkPrimary)
                .fixedSize()
        }
    }

    private var paperMenu: some View {
        Menu {
            ForEach(PaperLayoutMode.allCases) { mode in
                Button {
                    store.paperMode = mode
                } label: {
                    Label(
                        l10n.paperModeName(mode, practiceLanguage: store.practiceLanguage),
                        systemImage: store.paperMode == mode ? "checkmark" : ""
                    )
                }
            }
            Divider()
            ForEach(GuideFlowMode.allCases) { flow in
                Button {
                    store.guideFlowMode = flow
                } label: {
                    Label(
                        l10n.guideFlowName(flow),
                        systemImage: store.guideFlowMode == flow ? "checkmark" : ""
                    )
                }
            }
        } label: {
            Text("\(l10n.paperModeName(store.paperMode, practiceLanguage: store.practiceLanguage)) ▾")
                .font(.system(size: 11, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.sage)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Theme.sageSoft)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.sage, lineWidth: 1))
        }
    }

    private func fontButton(maxWidth: CGFloat) -> some View {
        Button(action: onOpenFontManager) {
            Text("\(activeFont.displayName) ▾")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .lineLimit(1)
                .frame(maxWidth: maxWidth)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(Theme.surfaceSoft)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
