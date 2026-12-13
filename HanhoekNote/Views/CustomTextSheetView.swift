import SwiftUI

/// 05. 내 문장 직접 입력 & 커리큘럼 선택 시트 (한글 / 영어 자동 감지 지원)
struct CustomTextSheetView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    var onApplied: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @Environment(\.windowSize) private var windowSize

    @State private var selectedTab: PracticeCategory = .custom
    @State private var inputText: String = ""
    @State private var pickedChars: [String] = []

    private var l10n: L10n { store.l10n }

    private var detectedInputLanguage: PracticeLanguage {
        let hasHangul = inputText.unicodeScalars.contains { (0xAC00...0xD7A3).contains($0.value) || (0x3131...0x318E).contains($0.value) }
        if hasHangul { return .korean }
        let hasLatin = inputText.unicodeScalars.contains { (0x41...0x5A).contains($0.value) || (0x61...0x7A).contains($0.value) }
        if hasLatin { return .english }
        return store.practiceLanguage
    }

    private var previewFont: PracticeFont {
        fontManager.selectedFont(for: detectedInputLanguage)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // 헤더
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(l10n.customSheetTitle)
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.customSheetSub)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                Button(l10n.close) { dismiss() }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                    .buttonStyle(.plain)
            }
            .padding(.bottom, 12)
            .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }

            // 탭 + 현재 연습 언어 스위처 (좁은 창: 탭은 가로로 밀어 보고 스위처는 아래 줄)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    categoryTabs
                    Spacer()
                    PracticeLanguageSwitcher(store: store, compact: true)
                }
                VStack(alignment: .leading, spacing: 10) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        categoryTabs
                    }
                    PracticeLanguageSwitcher(store: store, compact: true)
                        .fixedSize()
                }
            }

            if selectedTab == .custom {
                customInputBody
            } else {
                presetListBody
            }
        }
        .padding(windowSize.isCompactWindow ? 16 : 28)
        .background(Theme.surfacePaper)
        .onAppear {
            inputText = store.currentItem.text
            pickedChars = store.currentItem.focusCharacters
        }
    }

    private var categoryTabs: some View {
            HStack(spacing: 8) {
                ForEach([PracticeCategory.custom, .basics, .batchim, .sentences]) { cat in
                    let active = selectedTab == cat
                    Button {
                        selectedTab = cat
                    } label: {
                        Text(l10n.categoryName(cat, practiceLanguage: store.practiceLanguage))
                            .font(.system(size: 12, weight: .bold))
                            .lineLimit(1)
                            .fixedSize()
                            .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(active ? Theme.sageSoft : Theme.surfaceSoft)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(active ? Theme.sage : Theme.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
    }

    private var customInputBody: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(l10n.customInputLabel)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Text("\(inputText.count) / 60")
                        .font(.system(size: 12).monospacedDigit())
                        .foregroundStyle(Theme.inkSubtle)
                }

                TextEditor(text: $inputText)
                    .font(fontManager.swiftUIFont(for: previewFont, size: detectedInputLanguage == .english ? 22 : 20))
                    .foregroundStyle(Theme.inkPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(14)
                    .frame(height: 118)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.sage, lineWidth: 1.5)
                    )
                    .onChange(of: inputText) { _, newValue in
                        if newValue.count > 80 {
                            inputText = String(newValue.prefix(80))
                        }
                        let available = candidateChars(from: inputText)
                        pickedChars = pickedChars.filter { available.contains($0) }
                        if pickedChars.isEmpty {
                            pickedChars = Array(available.prefix(5))
                        }
                    }
            }

            // 1단계 칸 교정 글자 선택
            let candidates = candidateChars(from: inputText)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(l10n.customFocusTitle)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Text(l10n.customFocusHint)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.sage)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(candidates, id: \.self) { ch in
                            let isPicked = pickedChars.contains(ch)
                            Button {
                                togglePicked(ch)
                            } label: {
                                Text(ch)
                                    .font(fontManager.swiftUIFont(for: previewFont, size: detectedInputLanguage == .english ? 20 : 22))
                                    .foregroundStyle(isPicked ? Theme.sage : Theme.inkSecondary)
                                    .frame(minWidth: 48, minHeight: 48)
                                    .padding(.horizontal, 6)
                                    .background(isPicked ? Theme.sageSoft : Theme.surfaceCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .stroke(isPicked ? Theme.sage : Theme.border, lineWidth: 1.5)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            Spacer()

            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(l10n.customAutoSaveHint)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                        .fixedSize()
                    Spacer()
                    bottomButtons
                }
                VStack(alignment: .trailing, spacing: 10) {
                    Text(l10n.customAutoSaveHint)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    bottomButtons
                }
            }
            .padding(.top, 12)
            .overlay(alignment: .top) { Divider().overlay(Theme.border) }
        }
    }

    private var bottomButtons: some View {
            HStack(spacing: 8) {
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
                    store.applyCustomSentence(text: inputText, focusCharacters: pickedChars)
                    onApplied()
                    dismiss()
                } label: {
                    Text(l10n.applyCustomCTA)
                        .font(.system(size: 13, weight: .bold))
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(Theme.surfacePaper)
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Theme.inkSubtle : Theme.sage)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
    }

    private var presetListBody: some View {
        let lang = store.practiceLanguage
        let listFont = fontManager.selectedFont(for: lang)
        let items: [PracticeItem] = {
            switch selectedTab {
            case .basics: return PracticeCurriculum.basicsItems(for: lang)
            case .batchim: return PracticeCurriculum.secondaryItems(for: lang)
            case .sentences: return PracticeCurriculum.sentenceItems(for: lang)
            case .custom: return store.customItems.filter { $0.language == lang }
            }
        }()

        return ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(items) { item in
                    Button {
                        store.startPractice(with: item, overridePaperMode: store.paperMode)
                        onApplied()
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.text)
                                    .font(fontManager.swiftUIFont(for: listFont, size: lang == .english ? 19 : 17))
                                    .foregroundStyle(Theme.inkPrimary)
                                    .multilineTextAlignment(.leading)
                                Text("\(l10n.itemBadgeLabel(item)) · \(item.title)")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.sage)
                                if let source = item.source {
                                    PracticeAttributionView(source: source)
                                }
                                Text(item.subtitle)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.inkSecondary)
                            }
                            Spacer()
                            Text(l10n.selectArrow)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.sage)
                        }
                        .padding(14)
                        .background(Theme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func candidateChars(from text: String) -> [String] {
        PracticeItem.extractFocusCharacters(from: text, language: detectedInputLanguage, maxCount: 24)
    }

    private func togglePicked(_ ch: String) {
        if let idx = pickedChars.firstIndex(of: ch) {
            if pickedChars.count > 1 {
                pickedChars.remove(at: idx)
            }
        } else if pickedChars.count < 5 {
            pickedChars.append(ch)
        }
    }
}
