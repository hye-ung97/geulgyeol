import SwiftUI

/// 하단 통합 Apple Pencil 필기 툴바 (iPad mini 가로/세로 및 Split View에서도 글자 잘림 방지)
struct PenToolbarView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var canvasController: CanvasController
    var isCompact: Bool = false
    var onScrollUp: (() -> Void)? = nil
    var onScrollDown: (() -> Void)? = nil
    var onSave: (() -> Void)? = nil

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // 1단계: 넉넉한 폭 (iPad Pro/Air 가로, 또는 사이드바 접힘 시)
            fullToolbar

            // 2단계: 중간 폭 (iPad mini 가로/세로 — 펜 이름 100% 보존, 보조 컨트롤 아이콘화)
            mediumToolbar

            // 3단계: 매우 좁은 폭 (Split View 등)
            compactToolbar
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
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
            strokeWidthDots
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

    // MARK: - 2. Medium Layout (iPad mini 기본 폭 최적화)
    private var mediumToolbar: some View {
        HStack(spacing: 8) {
            penToolButtons(showIcon: true, horizontalPadding: 9)
            divider
            strokeWidthMenu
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

    // MARK: - 3. Compact Layout (Split View 등 초협소 폭)
    private var compactToolbar: some View {
        HStack(spacing: 6) {
            penToolButtons(showIcon: false, horizontalPadding: 8)
            divider
            strokeWidthMenu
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
                        Text(tool.rawValue)
                            .font(.system(size: 12, weight: .bold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.horizontal, horizontalPadding)
                    .frame(height: 33)
                    .foregroundStyle(isSelected ? Theme.surfaceCard : Theme.inkSecondary)
                    .background(isSelected ? Theme.sage : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var strokeWidthDots: some View {
        HStack(spacing: 5) {
            ForEach(StrokeWidthOption.allCases) { option in
                let isSelected = store.selectedStrokeWidth == option
                Button {
                    store.selectedStrokeWidth = option
                } label: {
                    Circle()
                        .fill(isSelected ? Theme.sage : Theme.inkSecondary)
                        .frame(width: option.dotDiameter, height: option.dotDiameter)
                        .frame(width: 26, height: 26)
                        .background(isSelected ? Theme.surfaceCard : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(isSelected ? Theme.sage : Color.clear, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var strokeWidthMenu: some View {
        Menu {
            ForEach(StrokeWidthOption.allCases) { option in
                Button {
                    store.selectedStrokeWidth = option
                } label: {
                    let label = option == .thin ? "가늘게" : (option == .medium ? "보통" : "굵게")
                    Label(label, systemImage: store.selectedStrokeWidth == option ? "checkmark" : "")
                }
            }
        } label: {
            Circle()
                .fill(Theme.sage)
                .frame(width: store.selectedStrokeWidth.dotDiameter, height: store.selectedStrokeWidth.dotDiameter)
                .frame(width: 30, height: 30)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(Theme.borderStrong, lineWidth: 1)
                )
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var inkSwatches: some View {
        HStack(spacing: 7) {
            ForEach(InkColorOption.allCases) { ink in
                let isSelected = store.selectedInkColor == ink
                Button {
                    store.selectedInkColor = ink
                    if store.selectedTool == .eraser {
                        store.selectedTool = .fountainPen
                    }
                } label: {
                    Circle()
                        .fill(ink.color)
                        .frame(width: 19, height: 19)
                        .overlay(Circle().stroke(Theme.surfaceCard, lineWidth: 2))
                        .overlay(
                            Circle()
                                .stroke(isSelected ? Theme.sage : Theme.borderStrong, lineWidth: isSelected ? 2 : 1)
                                .padding(-2)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(ink.rawValue)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var inkSwatchesCompact: some View {
        HStack(spacing: 5) {
            ForEach(InkColorOption.allCases) { ink in
                let isSelected = store.selectedInkColor == ink
                Button {
                    store.selectedInkColor = ink
                    if store.selectedTool == .eraser {
                        store.selectedTool = .fountainPen
                    }
                } label: {
                    Circle()
                        .fill(ink.color)
                        .frame(width: 16, height: 16)
                        .overlay(
                            Circle()
                                .stroke(isSelected ? Theme.sage : Theme.borderStrong, lineWidth: isSelected ? 2 : 1)
                                .padding(-1.5)
                        )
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
                    .frame(width: 28, height: 30)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("위로 스크롤")

            Button {
                onScrollDown?()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .frame(width: 28, height: 30)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("아래로 스크롤")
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
                    Text(store.isPencilOnly ? "펜슬 전용" : "펜슬+터치")
                        .font(.system(size: 11, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.horizontal, showLabel ? 9 : 8)
            .frame(height: 31)
            .foregroundStyle(store.isPencilOnly ? Theme.sage : Theme.butterInk)
            .background(store.isPencilOnly ? Theme.sageSoft : Theme.butter)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(store.isPencilOnly ? Theme.sage : Color(hex: 0xD8C27A), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityLabel(store.isPencilOnly ? "Apple Pencil 전용 켜짐" : "펜슬과 손가락 터치 모두 허용")
    }

    private func undoButton(showLabel: Bool) -> some View {
        Button {
            canvasController.undo()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 12, weight: .bold))
                if showLabel {
                    Text("실행취소")
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .foregroundStyle(canvasController.canUndo ? Theme.inkPrimary : Theme.inkSubtle)
            .padding(.horizontal, showLabel ? 8 : 7)
            .frame(height: 31)
        }
        .buttonStyle(.plain)
        .disabled(!canvasController.canUndo)
        .fixedSize(horizontal: true, vertical: false)
    }

    private func saveButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("저장")
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(Theme.surfacePaper)
                .padding(.horizontal, 11)
                .frame(height: 31)
                .background(Theme.sage)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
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
