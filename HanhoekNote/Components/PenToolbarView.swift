import SwiftUI

/// 하단 통합 Apple Pencil 필기 툴바 (iPad mini 가로/세로 및 Split View에서도 글자 잘림 방지 + 넉넉한 터치 영역)
struct PenToolbarView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var canvasController: CanvasController
    var isCompact: Bool = false
    var onScrollUp: (() -> Void)? = nil
    var onScrollDown: (() -> Void)? = nil
    var onSave: (() -> Void)? = nil

    private var l10n: L10n { store.l10n }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // 1단계: 넉넉한 폭 (iPad Pro/Air 가로, 또는 사이드바 접힘 시)
            fullToolbar

            // 2단계: 중간 폭 (iPad mini 가로/세로 — 펜 이름 + 3단 굵기 버튼 모두 직접 탭 가능)
            mediumToolbar

            // 3단계: 매우 좁은 폭 (Split View 등 — 1탭 굵기 순환 버튼)
            compactToolbar

            // 4단계: Slide Over · 1/3 Split View — 펜 줄 / 굵기 · 색 · 저장 줄 2단
            twoRowToolbar

            // 마지막: 그래도 넘치면 가로로 밀어서 쓴다 (잘리지 않도록)
            ScrollView(.horizontal, showsIndicators: false) {
                twoRowToolbar
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.border, lineWidth: 1)
        )
    }

    // MARK: - 1. Full Layout
    private var fullToolbar: some View {
        HStack(spacing: 10) {
            penToolButtons(showIcon: true, horizontalPadding: 11)
            divider
            strokeWidthDots(buttonSize: 32)
            Spacer(minLength: 8)
            inkSwatches
            divider
            pencilOnlyButton(showLabel: true)
            if !store.isPencilOnly {
                touchScrollButtons
            }
            divider
            undoButton(showLabel: true)
            if let onSave, isCompact {
                saveButton(action: onSave)
            }
        }
    }

    // MARK: - 2. Medium Layout (iPad mini 기본 폭 최적화 — 3단 굵기 직접 탭!)
    private var mediumToolbar: some View {
        HStack(spacing: 8) {
            penToolButtons(showIcon: true, horizontalPadding: 9)
            divider
            strokeWidthDots(buttonSize: 30)
            Spacer(minLength: 4)
            inkSwatches
            divider
            pencilOnlyButton(showLabel: false)
            if !store.isPencilOnly {
                touchScrollButtons
            }
            undoButton(showLabel: false)
            if let onSave, isCompact {
                saveButton(action: onSave)
            }
        }
    }

    // MARK: - 3. Compact Layout (Split View 등 초협소 폭 — 1탭으로 굵기 순환)
    private var compactToolbar: some View {
        HStack(spacing: 6) {
            penToolButtons(showIcon: false, horizontalPadding: 8)
            divider
            strokeWidthCycleButton
            Spacer(minLength: 2)
            inkSwatchesCompact
            if !store.isPencilOnly {
                touchScrollButtons
            }
            undoButton(showLabel: false)
            if let onSave, isCompact {
                saveButton(action: onSave)
            }
        }
    }

    // MARK: - 4. Two-Row Layout (Slide Over 등 320pt 폭)
    private var twoRowToolbar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                ViewThatFits(in: .horizontal) {
                    penToolButtons(showIcon: false, horizontalPadding: 8)
                    penToolIconButtons
                }
                Spacer(minLength: 2)
                if !store.isPencilOnly {
                    touchScrollButtons
                }
                undoButton(showLabel: false)
            }
            HStack(spacing: 6) {
                strokeWidthCycleButton
                inkSwatchesCompact
                Spacer(minLength: 2)
                pencilOnlyButton(showLabel: false)
                if let onSave, isCompact {
                    saveButton(action: onSave)
                }
            }
        }
    }

    /// 펜 종류 아이콘만 (가장 좁은 폭)
    private var penToolIconButtons: some View {
        HStack(spacing: 2) {
            ForEach(PenToolType.allCases) { tool in
                let isSelected = store.selectedTool == tool
                Button {
                    store.selectedTool = tool
                } label: {
                    Image(systemName: tool.iconName)
                        .font(.system(size: 13, weight: .semibold))
                        .frame(width: 34, height: 34)
                        .foregroundStyle(isSelected ? Theme.surfaceCard : Theme.inkSecondary)
                        .background(isSelected ? Theme.sage : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(l10n.penToolName(tool))
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    // MARK: - Shared Controls
    private func penToolButtons(showIcon: Bool, horizontalPadding: CGFloat) -> some View {
        HStack(spacing: 4) {
            ForEach(PenToolType.allCases) { tool in
                let isSelected = store.selectedTool == tool
                Button {
                    store.selectedTool = tool
                } label: {
                    HStack(spacing: 4) {
                        if showIcon {
                            Image(systemName: tool.iconName)
                                .font(.system(size: 11, weight: .semibold))
                        }
                        Text(l10n.penToolName(tool))
                            .font(.system(size: 12, weight: .bold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.horizontal, horizontalPadding)
                    .frame(height: 34)
                    .foregroundStyle(isSelected ? Theme.surfaceCard : Theme.inkSecondary)
                    .background(isSelected ? Theme.sage : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    /// 3단 굵기 직접 선택 버튼 (넉넉한 히트 영역 + 지우개 상태에서도 탭하면 바로 펜으로 전환)
    private func strokeWidthDots(buttonSize: CGFloat) -> some View {
        HStack(spacing: 4) {
            ForEach(StrokeWidthOption.allCases) { option in
                let isSelected = store.selectedStrokeWidth == option
                Button {
                    store.selectedStrokeWidth = option
                    if store.selectedTool == .eraser {
                        store.selectedTool = store.lastDrawingTool
                    }
                } label: {
                    Circle()
                        .fill(isSelected ? Theme.sage : Theme.inkSecondary.opacity(0.72))
                        .frame(width: option.dotDiameter, height: option.dotDiameter)
                        .frame(width: buttonSize, height: 34)
                        .background(isSelected ? Theme.surfaceCard : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(isSelected ? Theme.sage : Color.clear, lineWidth: 1.5)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(strokeWidthLabel(option))
            }
        }
        .padding(2)
        .background(Theme.surfacePaper.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(Theme.border, lineWidth: 1)
        )
        .fixedSize(horizontal: true, vertical: false)
    }

    /// 초협소 폭용 1탭 굵기 순환 버튼 (탭할 때마다 가늘게 → 보통 → 굵게 즉시 변경)
    private var strokeWidthCycleButton: some View {
        Button {
            let all = StrokeWidthOption.allCases
            if let idx = all.firstIndex(of: store.selectedStrokeWidth) {
                store.selectedStrokeWidth = all[(idx + 1) % all.count]
            }
            if store.selectedTool == .eraser {
                store.selectedTool = store.lastDrawingTool
            }
        } label: {
            HStack(spacing: 5) {
                Circle()
                    .fill(Theme.sage)
                    .frame(width: store.selectedStrokeWidth.dotDiameter, height: store.selectedStrokeWidth.dotDiameter)
                Text(strokeWidthLabel(store.selectedStrokeWidth))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 9)
            .frame(height: 34)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Theme.borderStrong, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: false)
    }

    private func strokeWidthLabel(_ option: StrokeWidthOption) -> String {
        switch option {
        case .thin: return l10n.strokeThin
        case .medium: return l10n.strokeMedium
        case .thick: return l10n.strokeThick
        }
    }

    private var inkSwatches: some View {
        HStack(spacing: 4) {
            ForEach(InkColorOption.allCases) { ink in
                let isSelected = store.selectedInkColor == ink
                Button {
                    store.selectedInkColor = ink
                    if store.selectedTool == .eraser {
                        store.selectedTool = store.lastDrawingTool
                    }
                } label: {
                    Circle()
                        .fill(ink.color)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().stroke(Theme.surfaceCard, lineWidth: 2))
                        .overlay(
                            Circle()
                                .stroke(isSelected ? Theme.sage : Theme.borderStrong, lineWidth: isSelected ? 2 : 1)
                                .padding(-2)
                        )
                        .frame(width: 28, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(ink.rawValue)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var inkSwatchesCompact: some View {
        HStack(spacing: 3) {
            ForEach(InkColorOption.allCases) { ink in
                let isSelected = store.selectedInkColor == ink
                Button {
                    store.selectedInkColor = ink
                    if store.selectedTool == .eraser {
                        store.selectedTool = store.lastDrawingTool
                    }
                } label: {
                    Circle()
                        .fill(ink.color)
                        .frame(width: 17, height: 17)
                        .overlay(
                            Circle()
                                .stroke(isSelected ? Theme.sage : Theme.borderStrong, lineWidth: isSelected ? 2 : 1)
                                .padding(-1.5)
                        )
                        .frame(width: 25, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var touchScrollButtons: some View {
        HStack(spacing: 4) {
            Button {
                onScrollUp?()
            } label: {
                Image(systemName: "chevron.up")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .frame(width: 30, height: 32)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l10n.t("위로 스크롤", "Scroll Up"))

            Button {
                onScrollDown?()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .frame(width: 30, height: 32)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(l10n.t("아래로 스크롤", "Scroll Down"))
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func pencilOnlyButton(showLabel: Bool) -> some View {
        Button {
            store.isPencilOnly.toggle()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: store.isPencilOnly ? "applepencil.gen2" : "hand.draw")
                    .font(.system(size: 12, weight: .semibold))
                if showLabel {
                    Text(store.isPencilOnly ? l10n.pencilOnly : l10n.pencilAndTouch)
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.horizontal, showLabel ? 9 : 8)
            .frame(height: 32)
            .foregroundStyle(store.isPencilOnly ? Theme.sage : Theme.butterInk)
            .background(store.isPencilOnly ? Theme.sageSoft : Theme.butter)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(store.isPencilOnly ? Theme.sage : Color(hex: 0xD8C27A), lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityLabel(store.isPencilOnly ? l10n.pencilOnly : l10n.pencilAndTouch)
    }

    private func undoButton(showLabel: Bool) -> some View {
        Button {
            canvasController.undo()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 12, weight: .bold))
                if showLabel {
                    Text(l10n.undo)
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .foregroundStyle(canvasController.canUndo ? Theme.inkPrimary : Theme.inkSubtle)
            .padding(.horizontal, showLabel ? 8 : 7)
            .frame(height: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!canvasController.canUndo)
        .fixedSize(horizontal: true, vertical: false)
    }

    private func saveButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(l10n.saveShort)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.surfacePaper)
                .padding(.horizontal, 11)
                .frame(height: 32)
                .background(Theme.sage)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: false)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.borderStrong)
            .frame(width: 1, height: 20)
    }
}
