import SwiftUI
import UniformTypeIdentifiers

/// 06. 글꼴 관리 & 내 폰트(.ttf / .otf) 불러오기 시트
struct FontManagerSheetView: View {
    @ObservedObject var fontManager: FontManager
    var previewText: String
    @Environment(\.dismiss) private var dismiss

    @State private var isShowingImporter = false

    private var supportedFontTypes: [UTType] {
        var types: [UTType] = [.font]
        if let ttf = UTType(filenameExtension: "ttf") { types.append(ttf) }
        if let otf = UTType(filenameExtension: "otf") { types.append(otf) }
        return types
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // 헤더
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("연습 글꼴 관리")
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("기본 무료 한글 손글씨 폰트를 고르거나 보유한 .ttf / .otf 파일을 추가하세요")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                HStack(spacing: 8) {
                    Button {
                        isShowingImporter = true
                    } label: {
                        Text("+ 내 폰트 불러오기")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.surfacePaper)
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(Theme.sage)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button("닫기") { dismiss() }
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
            .padding(.bottom, 12)
            .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }

            // 미리보기 문장 바
            HStack {
                Text("미리보기 문장:")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                Text(previewText)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(1)
                Spacer()
                Text("실시간 적용")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.sage)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Theme.surfaceSoft)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))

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
                    // 기본 무료 폰트 4종
                    VStack(alignment: .leading, spacing: 10) {
                        Text("기본 제공 무료 폰트 (\(fontManager.bundledFonts.count)종 · OFL 1.1 상업적 무료)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            ForEach(fontManager.bundledFonts) { font in
                                fontCard(font)
                            }
                        }
                    }

                    // 사용자 추가 폰트
                    VStack(alignment: .leading, spacing: 10) {
                        Text("내가 추가한 폰트 (\(fontManager.customFonts.count))")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Theme.inkSecondary)

                        if fontManager.customFonts.isEmpty {
                            HStack {
                                Text("아직 추가한 폰트가 없습니다. 상단 '+ 내 폰트 불러오기'로 .ttf / .otf 파일을 추가할 수 있습니다.")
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
                                    let active = fontManager.selectedFontID == font.id
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(previewText)
                                                .font(fontManager.swiftUIFont(for: font, size: 19))
                                                .foregroundStyle(Theme.inkPrimary)
                                                .lineLimit(1)
                                            Text("\(font.displayName) · 로컬 저장")
                                                .font(.system(size: 11))
                                                .foregroundStyle(Theme.inkSecondary)
                                        }
                                        Spacer()
                                        HStack(spacing: 8) {
                                            Button {
                                                fontManager.selectedFontID = font.id
                                            } label: {
                                                Text(active ? "사용 중" : "적용")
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
                                                Text("삭제")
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
        .padding(28)
        .background(Theme.surfacePaper)
        .fileImporter(
            isPresented: $isShowingImporter,
            allowedContentTypes: supportedFontTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                fontManager.importCustomFont(from: url)
            }
        }
    }

    private func fontCard(_ font: PracticeFont) -> some View {
        let active = fontManager.selectedFontID == font.id
        return Button {
            fontManager.selectedFontID = font.id
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text(previewText)
                    .font(fontManager.swiftUIFont(for: font, size: 22))
                    .foregroundStyle(Theme.inkPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack {
                    Text(font.displayName)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(active ? Theme.sage : Theme.inkPrimary)
                    Spacer()
                    Text(active ? "선택됨" : font.styleTag)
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
