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
                .accessibilityHint("원문 출처 열기")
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

/// 가로 화면 좌측 위젯 사이드바 (시안 4+9 조합)
struct PracticeSidebarWidgets: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    var onGoHome: () -> Void
    var onOpenSentencePicker: () -> Void
    var onOpenFontManager: () -> Void

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 12) {
            // 1. 문장 카드
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Button(action: onGoHome) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 11, weight: .bold))
                            Text("홈으로")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundStyle(Theme.inkSecondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(store.currentItem.contentLabel)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.butterInk)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Theme.butter)
                        .clipShape(Capsule())
                }

                Text(store.currentItem.text)
                    .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 17))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let source = store.currentItem.source {
                    PracticeAttributionView(source: source, isLink: true)
                }

                Button(action: onOpenSentencePicker) {
                    HStack {
                        Text("다른 문장 · 직접 입력")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                        Text("바꾸기 →")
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
                    Text("글씨 크기")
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
                    Text("가이드 투명도")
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
                    Text("연습지 구성")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(PaperLayoutMode.allCases) { mode in
                            let active = store.paperMode == mode
                            Button {
                                store.paperMode = mode
                            } label: {
                                Text(mode.rawValue)
                                    .font(.system(size: 12, weight: .bold))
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

                VStack(alignment: .leading, spacing: 7) {
                    Text("가이드 흐름")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)

                    HStack(spacing: 8) {
                        ForEach(GuideFlowMode.allCases) { flow in
                            let active = store.guideFlowMode == flow
                            Button {
                                store.guideFlowMode = flow
                            } label: {
                                Text(flow.rawValue)
                                    .font(.system(size: 12, weight: .bold))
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
                        Text("연습 글꼴")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.inkPrimary)
                        Spacer()
                        Text("총 \(fontManager.allFonts.count)개 보유")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.inkSubtle)
                    }

                    // 현재 선택한 글꼴 프리뷰 선택기 (탭하면 전체 글꼴 관리 시트)
                    Button(action: onOpenFontManager) {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Text(fontManager.selectedFont.displayName)
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(Theme.sage)
                                    .lineLimit(1)
                                Spacer()
                                Text("변경 ▾")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.sage)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Theme.sageSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                            }

                            Text(store.currentItem.text)
                                .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 19))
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
                    let otherFonts = fontManager.quickSwitchCandidates
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(otherFonts) { font in
                            Button {
                                fontManager.selectedFontID = font.id
                            } label: {
                                Text(shortFontLabel(font.displayName))
                                    .font(fontManager.swiftUIFont(for: font, size: 12))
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
                            Text("+ 더보기 · 추가")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.sage)
                                .lineLimit(1)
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
        if let firstWord = name.split(separator: " ").first, name.count > 7 {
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

/// 세로(Portrait) 화면 상단 2단 퀵 컨트롤 바
struct PortraitTopControlBar: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    let metrics: AdaptiveLayoutMetrics
    var onGoHome: () -> Void
    var onOpenSentencePicker: () -> Void
    var onOpenFontManager: () -> Void
    var onClearCanvas: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button(action: onGoHome) {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .bold))
                        Text("홈")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(Theme.inkSecondary)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 3) {
                    Text(store.currentItem.text)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(2)
                    if let source = store.currentItem.source {
                        PracticeAttributionView(source: source, isLink: true)
                    }
                }

                Spacer()

                Button(action: onOpenSentencePicker) {
                    Text("문장 편집")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 30)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    store.isCompareOverlayOn.toggle()
                } label: {
                    Text(store.isCompareOverlayOn ? "원본 겹쳐보기 켜짐" : "원본 겹쳐보기")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(store.isCompareOverlayOn ? Theme.coral : Theme.inkPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 30)
                        .background(store.isCompareOverlayOn ? Theme.coralSoft : Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(store.isCompareOverlayOn ? Theme.coralBorder : Theme.borderStrong, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)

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
            }

            Divider().overlay(Theme.border)

            HStack(spacing: metrics.isMini ? 8 : 12) {
                HStack(spacing: 5) {
                    Text("크기")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .fixedSize()
                    Slider(value: $store.fontSize, in: 24...64, step: 1)
                        .frame(width: metrics.portraitSliderWidth)
                        .tint(Theme.sage)
                    Text("\(Int(store.fontSize))pt")
                        .font(.system(size: 12, weight: .heavy).monospacedDigit())
                        .foregroundStyle(Theme.sage)
                        .fixedSize()
                }

                HStack(spacing: 5) {
                    Text("투명도")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.inkSecondary)
                        .fixedSize()
                    Slider(value: $store.guideOpacity, in: 0.08...0.60, step: 0.02)
                        .frame(width: metrics.portraitOpacitySliderWidth)
                        .tint(Theme.sage)
                    Text("\(Int(store.guideOpacity * 100))%")
                        .font(.system(size: 12, weight: .bold).monospacedDigit())
                        .foregroundStyle(Theme.inkPrimary)
                        .fixedSize()
                }

                Spacer(minLength: 4)

                Menu {
                    ForEach(PaperLayoutMode.allCases) { mode in
                        Button {
                            store.paperMode = mode
                        } label: {
                            Label(mode.rawValue, systemImage: store.paperMode == mode ? "checkmark" : "")
                        }
                    }
                    Divider()
                    ForEach(GuideFlowMode.allCases) { flow in
                        Button {
                            store.guideFlowMode = flow
                        } label: {
                            Label(flow.rawValue, systemImage: store.guideFlowMode == flow ? "checkmark" : "")
                        }
                    }
                } label: {
                    Text("\(store.paperMode.rawValue) ▾")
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

                Button(action: onOpenFontManager) {
                    Text("\(fontManager.selectedFont.displayName) ▾")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                        .lineLimit(1)
                        .frame(maxWidth: metrics.isMini ? 104 : 150)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Theme.surfaceSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .paperCard(radius: Theme.radiusWidget, padding: 14)
    }
}
