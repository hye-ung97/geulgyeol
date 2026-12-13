import SwiftUI
import UniformTypeIdentifiers

/// 06. 글꼴 관리 & 내 폰트(.ttf / .otf) 불러오기 시트 (한글 13종 + 영어 8종 탭 전환)
struct FontManagerSheetView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    var previewText: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.windowSize) private var windowSize

    @State private var browsingLanguage: PracticeLanguage = .korean
    @State private var isShowingImporter = false

    private var l10n: L10n { store.l10n }

    private var effectivePreviewText: String {
        if browsingLanguage == store.practiceLanguage && !previewText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return previewText
        }
        return PracticeCurriculum.featured(for: browsingLanguage).text
    }

    private var selectedIDForBrowsingLanguage: String {
        fontManager.selectedFont(for: browsingLanguage).id
    }

    private var supportedFontTypes: [UTType] {
        var types: [UTType] = [.font]
        if let ttf = UTType(filenameExtension: "ttf") { types.append(ttf) }
        if let otf = UTType(filenameExtension: "otf") { types.append(otf) }
        return types
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // 헤더 (좁은 창: 제목 아래에 버튼 줄)
            ViewThatFits(in: .horizontal) {
                HStack {
                    sheetTitleBlock
                    Spacer()
                    headerButtons
                }
                VStack(alignment: .leading, spacing: 12) {
                    sheetTitleBlock
                    headerButtons
                }
            }
            .padding(.bottom, 12)
            .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }

            // 언어 탭 + 미리보기 문장 바 (좁은 창: 위아래로)
            if windowSize.isCompactWindow {
                VStack(alignment: .leading, spacing: 10) {
                    languageTabs
                    previewBar
                }
            } else {
                HStack(spacing: 12) {
                    languageTabs
                    previewBar
                }
            }

            if let errorMsg = fontManager.lastErrorMessage {
                Text(errorMsg)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.coral)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Theme.coralSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    let bundled = fontManager.bundledFonts(for: browsingLanguage)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(l10n.bundledFontSectionTitle) (\(bundled.count) · \(l10n.oflLicenseTag))")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: windowSize.isCompactWindow ? 1 : 2), spacing: 12) {
                            ForEach(bundled) { font in
                                fontCard(font)
                            }
                        }
                    }

                    // 사용자 추가 폰트
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(l10n.customFontSectionTitle) (\(fontManager.customFonts.count))")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)

                        if fontManager.customFonts.isEmpty {
                            HStack {
                                Text(l10n.emptyCustomFonts)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.inkSecondary)
                                Spacer()
                            }
                            .padding(16)
                            .background(Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
                        } else {
                            VStack(spacing: 8) {
                                ForEach(fontManager.customFonts) { font in
                                    let active = selectedIDForBrowsingLanguage == font.id
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(effectivePreviewText)
                                                .font(fontManager.swiftUIFont(for: font, size: browsingLanguage == .english ? 22 : 19))
                                                .foregroundStyle(Theme.inkPrimary)
                                                .lineLimit(1)
                                            Text("\(font.displayName) · \(l10n.localSavedTag)")
                                                .font(.system(size: 11))
                                                .foregroundStyle(Theme.inkSecondary)
                                        }
                                        Spacer()
                                        HStack(spacing: 8) {
                                            Button {
                                                fontManager.selectFont(font, for: browsingLanguage)
                                            } label: {
                                                Text(active ? l10n.inUseBadge : l10n.applyBadge)
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundStyle(active ? Theme.surfacePaper : Theme.sage)
                                                    .padding(.horizontal, 12)
                                                    .frame(height: 30)
                                                    .background(active ? Theme.sage : Theme.sageSoft)
                                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                            }
                                            .buttonStyle(.plain)

                                            Button {
                                                fontManager.deleteCustomFont(font)
                                            } label: {
                                                Text(l10n.delete)
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundStyle(Theme.coral)
                                                    .padding(.horizontal, 10)
                                                    .frame(height: 30)
                                                    .background(Theme.coralSoft)
                                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(14)
                                    .background(active ? Theme.sageSoft.opacity(0.6) : Theme.surfaceCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(active ? Theme.sage : Theme.border, lineWidth: 1.5)
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(windowSize.isCompactWindow ? 16 : 28)
        .background(Theme.surfacePaper)
        .onAppear {
            browsingLanguage = store.practiceLanguage
        }
        .fileImporter(
            isPresented: $isShowingImporter,
            allowedContentTypes: supportedFontTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                fontManager.importCustomFont(from: url, activeLanguage: browsingLanguage)
            }
        }
    }

    private func languageTab(_ lang: PracticeLanguage, label: String) -> some View {
        let active = browsingLanguage == lang
        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                browsingLanguage = lang
            }
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(active ? Theme.surfacePaper : Theme.inkSecondary)
                .padding(.horizontal, 12)
                .frame(height: 30)
                .background(active ? Theme.sage : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var sheetTitleBlock: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(l10n.fontSheetTitle)
                .font(.system(size: 19, weight: .heavy))
                .foregroundStyle(Theme.inkPrimary)
            Text(l10n.fontSheetSub)
                .font(.system(size: 12))
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var headerButtons: some View {
        HStack(spacing: 8) {
            Button {
                isShowingImporter = true
            } label: {
                Text(l10n.importFontCTA)
                    .lineLimit(1)
                    .fixedSize()
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.surfacePaper)
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(Theme.sage)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)

            Button(l10n.close) { dismiss() }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                .buttonStyle(.plain)
        }
    }

    private var languageTabs: some View {
        HStack(spacing: 4) {
            languageTab(.korean, label: l10n.t("한글 (\(fontManager.koreanBundledFonts.count))", "Korean (\(fontManager.koreanBundledFonts.count))"))
            languageTab(.english, label: "English (\(fontManager.englishBundledFonts.count))")
        }
        .padding(3)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var previewBar: some View {
        HStack {
            Text(l10n.previewLabel)
                .font(.system(size: 12))
                .foregroundStyle(Theme.inkSecondary)
                .fixedSize()
            Text(effectivePreviewText)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .lineLimit(1)
            Spacer()
            Text(l10n.liveApplyBadge)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.sage)
                .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func fontCard(_ font: PracticeFont) -> some View {
        let active = selectedIDForBrowsingLanguage == font.id
        return Button {
            fontManager.selectFont(font, for: browsingLanguage)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text(effectivePreviewText)
                    .font(fontManager.swiftUIFont(for: font, size: browsingLanguage == .english ? 26 : 22))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack {
                    Text(font.displayName)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(active ? Theme.sage : Theme.inkPrimary)
                    Spacer()
                    Text(active ? l10n.selectedBadge : font.styleTag)
                        .font(.system(size: 11, weight: active ? .bold : .regular))
                        .foregroundStyle(active ? Theme.sage : Theme.inkSecondary)
                }
            }
            .padding(16)
            .background(active ? Theme.sageSoft : Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(active ? Theme.sage : Theme.border, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
