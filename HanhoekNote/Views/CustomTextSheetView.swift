import SwiftUI

/// 05. 내 문장 직접 입력 & 커리큘럼 선택 시트
struct CustomTextSheetView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    var onApplied: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: PracticeCategory = .custom
    @State private var inputText: String = ""
    @State private var pickedChars: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // 헤더
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("연습할 문장 고르기 · 직접 입력")
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("좋아하는 책 구절, 내 이름, 명언을 입력하면 바로 연습지로 바뀝니다")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                Button("닫기") { dismiss() }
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

            // 탭
            HStack(spacing: 8) {
                ForEach([PracticeCategory.custom, .basics, .batchim, .sentences]) { cat in
                    let active = selectedTab == cat
                    Button {
                        selectedTab = cat
                    } label: {
                        Text(cat.rawValue)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                            .padding(.horizontal, 14)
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
                Spacer()
            }

            if selectedTab == .custom {
                customInputBody
            } else {
                presetListBody
            }
        }
        .padding(28)
        .background(Theme.surfacePaper)
        .onAppear {
            inputText = store.currentItem.text
            pickedChars = store.currentItem.focusCharacters
        }
    }

    private var customInputBody: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("연습 문장 입력 (최대 60자 권장)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Text("\(inputText.count) / 60자")
                        .font(.system(size: 12).monospacedDigit())
                        .foregroundStyle(Theme.inkSubtle)
                }

                TextEditor(text: $inputText)
                    .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 20))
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
                        let available = allUniqueHangulChars(from: inputText)
                        pickedChars = pickedChars.filter { available.contains($0) }
                        if pickedChars.isEmpty {
                            pickedChars = Array(available.prefix(5))
                        }
                    }
            }

            // 1단계 칸 교정 글자 선택
            let candidates = allUniqueHangulChars(from: inputText)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("1단계 칸 교정 글자 선택 (최대 5글자)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)
                    Spacer()
                    Text("탭해서 원하는 글자만 골라보세요")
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
                                    .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 22))
                                    .foregroundStyle(isPicked ? Theme.sage : Theme.inkSecondary)
                                    .frame(width: 48, height: 48)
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

            HStack {
                Text("입력한 문장은 기기에 자동 저장되어 언제든 다시 연습할 수 있습니다")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                Spacer()
                Button("취소") { dismiss() }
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
                    Text("이 문장으로 연습하기")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.surfacePaper)
                        .padding(.horizontal, 18)
                        .frame(height: 38)
                        .background(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Theme.inkSubtle : Theme.sage)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.top, 12)
            .overlay(alignment: .top) { Divider().overlay(Theme.border) }
        }
    }

    private var presetListBody: some View {
        let items: [PracticeItem] = {
            switch selectedTab {
            case .basics: return PracticeCurriculum.basicsItems
            case .batchim: return PracticeCurriculum.batchimItems
            case .sentences: return PracticeCurriculum.sentenceItems
            case .custom: return store.customItems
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
                                    .font(fontManager.swiftUIFont(for: fontManager.selectedFont, size: 17))
                                    .foregroundStyle(Theme.inkPrimary)
                                Text("\(item.contentLabel) · \(item.title)")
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
                            Text("선택 →")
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

    private func allUniqueHangulChars(from text: String) -> [String] {
        PracticeItem.extractFocusCharacters(from: text, maxCount: 24)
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
