import SwiftUI
import UIKit

/// 글씨 크기에 맞춰 끝 글자 잘림 없이 어절 단위로 정확히 줄바꿈하는 헬퍼
enum PaperPaginationHelper {
    static func wrapText(
        _ text: String,
        postScriptName: String,
        fontSize: CGFloat,
        maxWidth: CGFloat,
        isEnglish: Bool = false
    ) -> [String] {
        let usableWidth = max(140, maxWidth - (isEnglish ? 52 : 44))
        let uiFont: UIFont = {
            if !postScriptName.isEmpty, let custom = UIFont(name: postScriptName, size: fontSize) {
                return custom
            }
            return UIFont.systemFont(ofSize: fontSize, weight: .regular)
        }()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: uiFont,
            .kern: isEnglish ? 0.6 : 2.2
        ]

        func measure(_ s: String) -> CGFloat {
            (s as NSString).size(withAttributes: attrs).width + 10
        }

        let words = text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard !words.isEmpty else { return [text] }

        var lines: [String] = []
        var current = ""

        for word in words {
            let candidate = current.isEmpty ? word : "\(current) \(word)"
            if measure(candidate) <= usableWidth {
                current = candidate
            } else if current.isEmpty {
                var chunk = ""
                for ch in word {
                    let next = chunk + String(ch)
                    if measure(next) <= usableWidth || chunk.isEmpty {
                        chunk = next
                    } else {
                        lines.append(chunk)
                        chunk = String(ch)
                    }
                }
                current = chunk
            } else {
                lines.append(current)
                current = word
            }
        }

        if !current.isEmpty {
            lines.append(current)
        }
        return lines
    }

    static func gridColumns(for fontSize: CGFloat, availableWidth: CGFloat, isEnglish: Bool = false) -> Int {
        let desiredCellWidth = isEnglish
            ? max(130, min(250, fontSize * 3.1))
            : max(106, min(220, fontSize * 2.55))
        let spacing: CGFloat = 12
        let cols = Int((availableWidth + spacing) / (desiredCellWidth + spacing))
        return max(2, min(isEnglish ? 5 : 6, cols))
    }

    static func sectionCount(for paperMode: PaperLayoutMode) -> Int {
        switch paperMode {
        case .hybrid: return 4
        case .gridOnly: return 3
        case .linedOnly: return 4
        case .blank: return 1
        }
    }
}

/// 스크롤 가능한 전체 연습 시트 가이드 레이어 (한글: 사분할 원고지·2선 / 영어: 4선 가이드 자동 전환!)
struct PaperGuideOverlay: View {
    let item: PracticeItem
    let paperMode: PaperLayoutMode
    let guideFlowMode: GuideFlowMode
    let font: PracticeFont
    let fontManager: FontManager
    let fontSize: Double
    let guideOpacity: Double
    let isCompareOverlayOn: Bool
    let availableWidth: CGFloat
    let l10n: L10n

    private var isEnglishPractice: Bool {
        item.language == .english
    }

    var body: some View {
        Group {
            switch paperMode {
            case .hybrid:
                hybridLayout
            case .gridOnly:
                gridOnlyLayout
            case .linedOnly:
                linedOnlyLayout
            case .blank:
                blankLayout
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.bottom, 32)
        .allowsHitTesting(false)
    }

    // MARK: - 1. 혼합 (한글: 사분할 칸+줄 / 영어: 4선 알파벳+4선 문장)
    private var hybridLayout: some View {
        let cellHeight = isEnglishPractice
            ? max(106, min(176, CGFloat(fontSize) * 2.6))
            : max(102, min(184, CGFloat(fontSize) * 2.75))
        let boxCount = PaperPaginationHelper.gridColumns(
            for: CGFloat(fontSize) * 0.92,
            availableWidth: availableWidth,
            isEnglish: isEnglishPractice
        )
        let chars = buildHybridCells(count: boxCount)

        let wrappedLines = PaperPaginationHelper.wrapText(
            item.text,
            postScriptName: font.postScriptName,
            fontSize: CGFloat(fontSize),
            maxWidth: availableWidth,
            isEnglish: isEnglishPractice
        )
        let lineHeight = isEnglishPractice
            ? max(84, CGFloat(fontSize) * 2.15)
            : max(68, CGFloat(fontSize) * 2.05)

        return VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(isEnglishPractice
                         ? l10n.t("1단계 · 대소문자 높이 비율 잡기 (4선 칸)", "Step 1 · Letter Proportions (4-Line Box)")
                         : l10n.t("1단계 · 핵심 글자 칸 교정 (사분할)", "Step 1 · Key Character Grid"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Text(isCompareOverlayOn
                         ? l10n.t("원본 겹쳐보기 활성", "Overlay Guide Active")
                         : (isEnglishPractice
                            ? l10n.t("상단선 · x-높이 · 기준선 · 하단선", "Ascender · x-height · Baseline · Descender")
                            : l10n.t("손가락으로 위·아래 스크롤 가능", "Scroll with finger")))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(isCompareOverlayOn ? Theme.coral : Theme.inkSubtle)
                }

                HStack(spacing: 12) {
                    ForEach(0..<boxCount, id: \.self) { idx in
                        let cellInfo = chars[idx]
                        if isEnglishPractice {
                            EnglishFourLineBoxView(
                                text: cellInfo.char,
                                stepLabel: cellInfo.label,
                                opacity: cellInfo.opacity,
                                isCompareGhost: cellInfo.isCompareGhost,
                                font: fontManager.swiftUIFont(for: font, size: max(40, min(96, CGFloat(fontSize) * 1.35))),
                                height: cellHeight
                            )
                        } else {
                            ManuscriptCellView(
                                character: cellInfo.char,
                                stepLabel: cellInfo.label,
                                opacity: cellInfo.opacity,
                                isCompareGhost: cellInfo.isCompareGhost,
                                font: fontManager.swiftUIFont(for: font, size: max(44, min(124, CGFloat(fontSize) * 1.65))),
                                height: cellHeight
                            )
                        }
                    }
                }
            }
            .id("section-0")

            sentenceStageBlock(
                stageTitle: l10n.t("2단계 · 진한 가이드 따라쓰기 (\(Int(guideOpacity * 100))%)", "Step 2 · Strong Guide (\(Int(guideOpacity * 100))%)"),
                lines: wrappedLines,
                opacity: guideOpacity,
                isCompareGhost: false,
                lineHeight: lineHeight
            )
            .id("section-1")

            let faintOp = guideFlowMode == .uniform ? guideOpacity : guideOpacity * 0.48
            sentenceStageBlock(
                stageTitle: guideFlowMode == .uniform
                    ? l10n.t("2단계 · 이어서 따라쓰기 (\(Int(faintOp * 100))%)", "Step 2 · Continue Tracing (\(Int(faintOp * 100))%)")
                    : l10n.t("3단계 · 흐린 가이드 따라쓰기 (\(Int(faintOp * 100))%)", "Step 3 · Soft Guide (\(Int(faintOp * 100))%)"),
                lines: wrappedLines,
                opacity: faintOp,
                isCompareGhost: false,
                lineHeight: lineHeight
            )
            .id("section-2")

            sentenceStageBlock(
                stageTitle: isCompareOverlayOn
                    ? l10n.t("4단계 · 빈 줄 혼자 쓰기 + 원본 겹쳐보기", "Step 4 · Freehand + Overlay Guide")
                    : l10n.t("4단계 · 빈 줄 혼자 쓰기", "Step 4 · Freehand Practice"),
                lines: wrappedLines,
                opacity: guideFlowMode == .uniform ? guideOpacity : (isCompareOverlayOn ? 0.28 : 0),
                isCompareGhost: guideFlowMode != .uniform && isCompareOverlayOn,
                lineHeight: lineHeight
            )
            .id("section-3")
        }
    }

    // MARK: - 2. 칸 전용 (한글 원고지 / 영어 4선 알파벳)
    private var gridOnlyLayout: some View {
        let cols = PaperPaginationHelper.gridColumns(for: CGFloat(fontSize), availableWidth: availableWidth, isEnglish: isEnglishPractice)
        let cellHeight = isEnglishPractice
            ? max(112, min(194, CGFloat(fontSize) * 2.75))
            : max(112, min(220, CGFloat(fontSize) * 2.95))
        let chars = normalizedChars(from: item.focusCharacters, fallback: item.text, count: max(cols, item.focusCharacters.count))
        let rowChars = Array(chars.prefix(cols))

        return VStack(alignment: .leading, spacing: 20) {
            ForEach(0..<3, id: \.self) { row in
                let spec = gridRowSpec(row: row)
                VStack(alignment: .leading, spacing: 8) {
                    Text(l10n.t("\(row + 1)행 · \(spec.label)", "Row \(row + 1) · \(spec.label)"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(spec.isCompareGhost ? Theme.coral : Theme.inkSecondary)

                    HStack(spacing: 12) {
                        ForEach(0..<cols, id: \.self) { col in
                            if isEnglishPractice {
                                EnglishFourLineBoxView(
                                    text: rowChars[col],
                                    stepLabel: nil,
                                    opacity: spec.opacity,
                                    isCompareGhost: spec.isCompareGhost,
                                    font: fontManager.swiftUIFont(for: font, size: max(44, min(110, CGFloat(fontSize) * 1.45))),
                                    height: cellHeight
                                )
                            } else {
                                ManuscriptCellView(
                                    character: rowChars[col],
                                    stepLabel: nil,
                                    opacity: spec.opacity,
                                    isCompareGhost: spec.isCompareGhost,
                                    font: fontManager.swiftUIFont(for: font, size: max(50, min(148, CGFloat(fontSize) * 1.85))),
                                    height: cellHeight
                                )
                            }
                        }
                    }
                }
                .id("section-\(row)")
            }
        }
    }

    // MARK: - 3. 줄노트만 (한글 2선 / 영어 4선)
    private var linedOnlyLayout: some View {
        let wrappedLines = PaperPaginationHelper.wrapText(
            item.text,
            postScriptName: font.postScriptName,
            fontSize: CGFloat(fontSize),
            maxWidth: availableWidth,
            isEnglish: isEnglishPractice
        )
        let lineHeight = isEnglishPractice
            ? max(88, CGFloat(fontSize) * 2.2)
            : max(72, CGFloat(fontSize) * 2.1)

        return VStack(alignment: .leading, spacing: 24) {
            sentenceStageBlock(
                stageTitle: l10n.t("1단계 · 진한 가이드 (\(Int(guideOpacity * 100))%)", "Step 1 · Strong Guide (\(Int(guideOpacity * 100))%)"),
                lines: wrappedLines,
                opacity: guideOpacity,
                isCompareGhost: false,
                lineHeight: lineHeight
            )
            .id("section-0")

            let op2 = guideFlowMode == .uniform ? guideOpacity : guideOpacity * 0.52
            sentenceStageBlock(
                stageTitle: l10n.t("2단계 · 흐린 가이드 (\(Int(op2 * 100))%)", "Step 2 · Soft Guide (\(Int(op2 * 100))%)"),
                lines: wrappedLines,
                opacity: op2,
                isCompareGhost: false,
                lineHeight: lineHeight
            )
            .id("section-1")

            let op3 = guideFlowMode == .uniform ? guideOpacity : guideOpacity * 0.25
            sentenceStageBlock(
                stageTitle: l10n.t("3단계 · 아주 흐린 가이드 (\(Int(op3 * 100))%)", "Step 3 · Faint Guide (\(Int(op3 * 100))%)"),
                lines: wrappedLines,
                opacity: op3,
                isCompareGhost: false,
                lineHeight: lineHeight
            )
            .id("section-2")

            sentenceStageBlock(
                stageTitle: isCompareOverlayOn
                    ? l10n.t("4단계 · 빈 줄 혼자 쓰기 + 원본 겹쳐보기", "Step 4 · Freehand + Overlay Guide")
                    : l10n.t("4단계 · 빈 줄 혼자 쓰기", "Step 4 · Freehand Practice"),
                lines: wrappedLines,
                opacity: guideFlowMode == .uniform ? guideOpacity : (isCompareOverlayOn ? 0.28 : 0),
                isCompareGhost: guideFlowMode != .uniform && isCompareOverlayOn,
                lineHeight: lineHeight
            )
            .id("section-3")
        }
    }

    // MARK: - 4. 빈 연습지
    private var blankLayout: some View {
        let wrappedLines = PaperPaginationHelper.wrapText(
            item.text,
            postScriptName: font.postScriptName,
            fontSize: CGFloat(fontSize),
            maxWidth: availableWidth,
            isEnglish: isEnglishPractice
        )
        let lineHeight = isEnglishPractice ? max(88, CGFloat(fontSize) * 2.2) : max(74, CGFloat(fontSize) * 2.1)

        return VStack(alignment: .leading, spacing: 18) {
            if isCompareOverlayOn {
                Text(l10n.t("원본 겹쳐보기 활성 · 자유 연습 시트", "Overlay Guide Active · Blank Sheet"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.coral)
                ForEach(Array(wrappedLines.enumerated()), id: \.offset) { idx, segment in
                    if isEnglishPractice {
                        EnglishFourLineRuledView(
                            text: segment,
                            label: l10n.t("원본 대조 \(idx + 1)줄", "Overlay \(idx + 1)"),
                            opacity: 0.28,
                            isCompareGhost: true,
                            font: fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)),
                            height: lineHeight
                        )
                    } else {
                        RuledLineView(
                            text: segment,
                            label: l10n.t("원본 대조 \(idx + 1)줄", "Overlay \(idx + 1)"),
                            opacity: 0.28,
                            isCompareGhost: true,
                            font: fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)),
                            height: lineHeight
                        )
                    }
                }
            } else {
                Text(l10n.t("가이드 없는 자유 연습지입니다 · 필요할 때 상단 '원본 겹쳐보기'를 켜세요", "Blank practice sheet · Toggle 'Overlay Guide' anytime to compare"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.inkSubtle.opacity(0.75))
                    .padding(.top, 24)
            }
            Spacer(minLength: 360)
        }
        .id("section-0")
    }

    private func sentenceStageBlock(
        stageTitle: String,
        lines: [String],
        opacity: Double,
        isCompareGhost: Bool,
        lineHeight: CGFloat
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(stageTitle)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkSecondary)
                Spacer()
                if lines.count > 1 {
                    Text(l10n.t("\(lines.count)줄 자동 나눔", "\(lines.count) wrapped lines"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.inkSubtle)
                }
            }

            ForEach(Array(lines.enumerated()), id: \.offset) { idx, lineText in
                let label: String? = lines.count > 1 ? "\(idx + 1) / \(lines.count)" : nil
                if isEnglishPractice {
                    EnglishFourLineRuledView(
                        text: lineText,
                        label: label,
                        opacity: opacity,
                        isCompareGhost: isCompareGhost,
                        font: fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)),
                        height: lineHeight
                    )
                } else {
                    RuledLineView(
                        text: lineText,
                        label: label,
                        opacity: opacity,
                        isCompareGhost: isCompareGhost,
                        font: fontManager.swiftUIFont(for: font, size: CGFloat(fontSize)),
                        height: lineHeight
                    )
                }
            }
        }
    }

    // MARK: - Helpers
    private struct CellSpec {
        let char: String
        let label: String
        let opacity: Double
        let isCompareGhost: Bool
    }

    private struct RowSpec {
        let label: String
        let opacity: Double
        let isCompareGhost: Bool
    }

    private func buildHybridCells(count: Int) -> [CellSpec] {
        let source = normalizedChars(from: item.focusCharacters, fallback: item.text, count: max(2, count))
        var specs: [CellSpec] = []

        for idx in 0..<count {
            if guideFlowMode == .uniform {
                let ch = source[idx % source.count]
                specs.append(CellSpec(char: ch, label: l10n.t("따라쓰기", "Trace"), opacity: guideOpacity, isCompareGhost: false))
                continue
            }

            if idx == count - 1 {
                let ch = source[0]
                if isCompareOverlayOn {
                    specs.append(CellSpec(char: ch, label: l10n.t("원본 대조", "Overlay"), opacity: 0.30, isCompareGhost: true))
                } else {
                    specs.append(CellSpec(char: "", label: l10n.t("빈칸", "Free"), opacity: 0, isCompareGhost: false))
                }
            } else {
                let charIdx = idx / 2
                let ch = source[charIdx % source.count]
                let isFaint = (idx % 2 == 1)
                if isFaint && isCompareOverlayOn && idx == count - 2 {
                    specs.append(CellSpec(char: ch, label: l10n.t("원본 대조", "Overlay"), opacity: 0.30, isCompareGhost: true))
                } else {
                    specs.append(
                        CellSpec(
                            char: ch,
                            label: isFaint ? l10n.t("흐리게", "Soft") : l10n.t("진하게", "Trace"),
                            opacity: isFaint ? guideOpacity * 0.48 : guideOpacity,
                            isCompareGhost: false
                        )
                    )
                }
            }
        }
        return specs
    }

    private func gridRowSpec(row: Int) -> RowSpec {
        if guideFlowMode == .uniform {
            return RowSpec(label: l10n.t("가이드 \(Int(guideOpacity * 100))%", "Guide \(Int(guideOpacity * 100))%"), opacity: guideOpacity, isCompareGhost: false)
        }
        switch row {
        case 0:
            return RowSpec(label: l10n.t("진한 가이드 (\(Int(guideOpacity * 100))%)", "Strong Guide (\(Int(guideOpacity * 100))%)"), opacity: guideOpacity, isCompareGhost: false)
        case 1:
            let op = guideOpacity * 0.48
            return RowSpec(label: l10n.t("흐린 가이드 (\(Int(op * 100))%)", "Soft Guide (\(Int(op * 100))%)"), opacity: op, isCompareGhost: false)
        default:
            if isCompareOverlayOn {
                return RowSpec(label: l10n.t("빈칸 + 원본 겹쳐보기", "Freehand + Overlay"), opacity: 0.30, isCompareGhost: true)
            } else {
                return RowSpec(label: l10n.t("빈칸 혼자 쓰기", "Freehand Practice"), opacity: 0, isCompareGhost: false)
            }
        }
    }

    private func normalizedChars(from focus: [String], fallback: String, count: Int) -> [String] {
        var list = focus.filter { !$0.isEmpty }
        if list.isEmpty {
            list = PracticeItem.extractFocusCharacters(from: fallback, language: item.language, maxCount: count)
        }
        while list.count < count {
            list.append(list[list.count % max(1, list.count)])
        }
        return list
    }
}

// MARK: - 한글 사분할 원고지 칸
private struct ManuscriptCellView: View {
    let character: String
    let stepLabel: String?
    let opacity: Double
    let isCompareGhost: Bool
    let font: Font
    let height: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.radiusCell, style: .continuous)
                .fill(Theme.surfaceCard)

            GeometryReader { geo in
                Path { path in
                    let midX = geo.size.width / 2
                    let midY = geo.size.height / 2
                    path.move(to: CGPoint(x: midX, y: 12))
                    path.addLine(to: CGPoint(x: midX, y: geo.size.height - 12))
                    path.move(to: CGPoint(x: 12, y: midY))
                    path.addLine(to: CGPoint(x: geo.size.width - 12, y: midY))
                }
                .stroke(Theme.gridInner, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }

            if !character.isEmpty && opacity > 0 {
                Text(character)
                    .font(font)
                    .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkPrimary)
                    .opacity(opacity)
                    .lineLimit(1)
            }

            if let stepLabel {
                VStack {
                    HStack {
                        Text(stepLabel)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkSubtle)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, 7)
                .padding(.leading, 10)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.radiusCell, style: .continuous)
                .stroke(Theme.gridOuter, lineWidth: 1.5)
        )
    }
}

// MARK: - 영어 전용 4선 알파벳 칸 (Ascender / x-height / Baseline / Descender)
private struct EnglishFourLineBoxView: View {
    let text: String
    let stepLabel: String?
    let opacity: Double
    let isCompareGhost: Bool
    let font: Font
    let height: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.radiusCell, style: .continuous)
                .fill(Theme.surfaceCard)

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                // 4선 비율: 20% 상단선, 44% x-height 점선, 74% 기준선 실선, 90% 하단선
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.20)); p.addLine(to: CGPoint(x: w, y: h * 0.20))
                    p.move(to: CGPoint(x: 0, y: h * 0.90)); p.addLine(to: CGPoint(x: w, y: h * 0.90))
                }
                .stroke(Theme.gridInner, lineWidth: 1)

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.44)); p.addLine(to: CGPoint(x: w, y: h * 0.44))
                }
                .stroke(Theme.gridOuter, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.74)); p.addLine(to: CGPoint(x: w, y: h * 0.74))
                }
                .stroke(Color(hex: 0x95AF97), lineWidth: 1.5)
            }

            if !text.isEmpty && opacity > 0 {
                Text(text)
                    .font(font)
                    .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkPrimary)
                    .opacity(opacity)
                    .lineLimit(1)
            }

            if let stepLabel {
                VStack {
                    HStack {
                        Text(stepLabel)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkSubtle)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, 5)
                .padding(.leading, 9)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.radiusCell, style: .continuous)
                .stroke(Theme.gridOuter, lineWidth: 1.5)
        )
    }
}

// MARK: - 한글 줄노트 한 줄
private struct RuledLineView: View {
    let text: String
    let label: String?
    let opacity: Double
    let isCompareGhost: Bool
    let font: Font
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { geo in
                Path { path in
                    let midY = geo.size.height * 0.5
                    path.move(to: CGPoint(x: 0, y: midY))
                    path.addLine(to: CGPoint(x: geo.size.width, y: midY))
                }
                .stroke(Theme.ruleMid, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }

            if let label {
                VStack(alignment: .leading, spacing: 0) {
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkSubtle)
                    Spacer(minLength: 0)
                }
            }

            if opacity > 0 {
                Text(text)
                    .font(font)
                    .tracking(2.0)
                    .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkPrimary)
                    .opacity(opacity)
                    .lineLimit(1)
                    .padding(.bottom, 10)
            }

            Rectangle()
                .fill(Theme.ruleLine)
                .frame(height: 1.5)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }
}

// MARK: - 영어 전용 4선 줄노트 한 줄 (Ascender / x-height / Baseline / Descender)
private struct EnglishFourLineRuledView: View {
    let text: String
    let label: String?
    let opacity: Double
    let isCompareGhost: Bool
    let font: Font
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .leading) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                // 4선 가이드
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.16)); p.addLine(to: CGPoint(x: w, y: h * 0.16))
                    p.move(to: CGPoint(x: 0, y: h * 0.92)); p.addLine(to: CGPoint(x: w, y: h * 0.92))
                }
                .stroke(Theme.ruleMid, lineWidth: 1)

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.42)); p.addLine(to: CGPoint(x: w, y: h * 0.42))
                }
                .stroke(Theme.gridOuter, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.74)); p.addLine(to: CGPoint(x: w, y: h * 0.74))
                }
                .stroke(Color(hex: 0x95AF97), lineWidth: 1.5)
            }

            if let label {
                VStack(alignment: .leading, spacing: 0) {
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkSubtle)
                    Spacer(minLength: 0)
                }
            }

            if opacity > 0 {
                Text(text)
                    .font(font)
                    .tracking(0.5)
                    .foregroundStyle(isCompareGhost ? Theme.coral : Theme.inkPrimary)
                    .opacity(opacity)
                    .lineLimit(1)
                    .padding(.leading, 6)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }
}
