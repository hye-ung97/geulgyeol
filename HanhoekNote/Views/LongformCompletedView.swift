import SwiftUI
import UIKit

/// 04. 긴 글 필사 완주 작품 모아보기 (작품 노트 스프레드 & 사진 앱 전체 저장)
struct LongformCompletedSheetView: View {
    let work: LongformWork
    @ObservedObject var store: PracticeStore
    @ObservedObject var longformStore: LongformStore
    var onReopenPage: (Int) -> Void
    var onPickNext: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.windowSize) private var windowSize

    @State private var exportStatusMessage: String? = nil

    private var l10n: L10n { store.l10n }
    private var progress: LongformWorkProgress? { longformStore.progress(for: work.id) }

    var body: some View {
        let completedCount = progress?.completedPageIDs.count ?? 0
        let total = work.pages.count
        let isFullyCompleted = progress?.isCompleted(totalPages: total) == true

        VStack(alignment: .leading, spacing: 18) {
            // 상단 완주 축하 배너 (좁은 창: 버튼을 글 아래로)
            let bannerLayout = windowSize.isCompactWindow
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
                : AnyLayout(HStackLayout(spacing: 16))
            bannerLayout {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(isFullyCompleted ? l10n.t("필사 완주!", "Completed!") : l10n.t("필사 노트 모아보기", "Work Notebook"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Theme.butterInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.butter)
                            .clipShape(Capsule())

                        if let msg = exportStatusMessage {
                            Text(msg)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.sage)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Theme.surfaceCard)
                                .clipShape(Capsule())
                        }
                    }

                    Text("\(work.author), 「\(work.title)」 \(total)페이지")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(Theme.sage)

                    Text(l10n.t(
                        "페이지별 필기가 하나의 필사 노트로 묶여 보관됩니다 · 각 페이지를 눌러 다시 다듬을 수 있어요",
                        "All pages of this work are bound together · tap any page to revisit or refine"
                    ))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                }

                if !windowSize.isCompactWindow {
                    Spacer()
                }

                VStack(alignment: .trailing, spacing: 8) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) { bannerButtons }
                        VStack(alignment: .leading, spacing: 8) { bannerButtons }
                    }
                }
            }
            .padding(18)
            .background(Theme.sageSoft)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous).stroke(Theme.sage, lineWidth: 1.5))


            // 4종 요약 통계 타일
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: windowSize.isCompactWindow ? 2 : 4), spacing: 10) {
                statTile(label: l10n.t("완주 페이지", "Pages Done"), value: "\(completedCount) / \(total)")
                statTile(label: l10n.t("필사 방식", "Mode"), value: (progress?.lastWriteMode ?? .trace) == .trace ? l10n.t("따라쓰기", "Trace") : l10n.t("보고 쓰기", "Copy"))
                statTile(label: l10n.t("사용 폰트", "Font"), value: progress?.lastFontName ?? "-")
                statTile(label: l10n.t("총 글자 수", "Characters"), value: l10n.t("약 \(work.totalCharacters)자", "~\(work.totalCharacters)"))
            }

            // 페이지 펼쳐보기 그리드
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: windowSize.isCompactWindow ? 1 : 3), spacing: 12) {
                    ForEach(Array(work.pages.enumerated()), id: \.element.id) { idx, page in
                        let isDone = progress?.completedPageIDs.contains(page.id) == true
                        Button {
                            onReopenPage(idx)
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                if let image = longformStore.loadSnapshotImage(workID: work.id, pageID: page.id) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 150)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.gridOuter, lineWidth: 1))
                                } else {
                                    VStack(alignment: .leading, spacing: 6) {
                                        ForEach(Array(page.lines.prefix(3).enumerated()), id: \.offset) { _, line in
                                            Text(line)
                                                .font(.system(size: 12))
                                                .foregroundStyle(Theme.inkSubtle)
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                        Text(l10n.t("아직 작성 전", "Not written yet"))
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(Theme.inkSubtle)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .frame(height: 150)
                                    .padding(12)
                                    .background(Theme.surfacePaper)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                                }

                                HStack {
                                    Text(page.label)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(Theme.inkPrimary)
                                    Spacer()
                                    Text(isDone ? l10n.t("완료 ✓", "Done ✓") : l10n.t("쓰러 가기 →", "Write →"))
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(isDone ? Theme.sage : Theme.inkSecondary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(isDone ? Theme.sageSoft : Theme.surfaceSoft)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(12)
                            .background(Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(isDone ? Theme.sage : Theme.border, lineWidth: isDone ? 1.5 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(windowSize.isCompactWindow ? 16 : 24)
        .background(Theme.surfacePaper)
    }

    @ViewBuilder
    private var bannerButtons: some View {
        Button {
            let count = longformStore.exportAllPagesToPhotos(for: work)
            exportStatusMessage = count > 0
                ? l10n.t("\(count)페이지가 사진 앱에 저장되었습니다", "Saved \(count) pages to Photos")
                : l10n.t("저장된 필기 페이지가 없습니다", "No handwritten pages yet")
        } label: {
            Text(l10n.t("사진 앱에 전체 저장", "Save All to Photos"))
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Theme.inkPrimary)
                .padding(.horizontal, 13)
                .frame(height: 34)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
        }
        .buttonStyle(.plain)

        Button {
            onPickNext()
        } label: {
            Text(l10n.t("서재로 이동 →", "Back to Library →"))
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Theme.surfacePaper)
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Theme.sage)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)

        Button(l10n.close) { dismiss() }
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Theme.inkSecondary)
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
            .buttonStyle(.plain)
    }

    private func statTile(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.inkSecondary)
            Text(value)
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(Theme.inkPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}
