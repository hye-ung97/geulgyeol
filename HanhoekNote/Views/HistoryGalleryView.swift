import SwiftUI
import UIKit

/// 07. 연습 기록 & 전/후 비교 갤러리 화면
struct HistoryGalleryView: View {
    @ObservedObject var store: PracticeStore
    @ObservedObject var fontManager: FontManager
    @Binding var activeSection: AppSection
    var onOpenCustomSheet: () -> Void
    var onOpenFontSheet: () -> Void

    @State private var selectedRecordForDetail: SavedPracticeRecord?
    @State private var exportMessage: String?

    private var l10n: L10n { store.l10n }

    var body: some View {
        GeometryReader { geo in
            let metrics = AdaptiveLayoutMetrics(size: geo.size)
            let isPortrait = metrics.usesStackedLayout

            Group {
                if isPortrait {
                    VStack(spacing: metrics.splitSpacing) {
                        HStack {
                            Button {
                                activeSection = .home
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                    Text(l10n.backToHome)
                                }
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.inkSecondary)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                            Text(l10n.galleryPortraitTitle)
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundStyle(Theme.inkPrimary)
                            Spacer()
                        }
                        ScrollView {
                            galleryBody.padding(metrics.sheetHorizontalPadding)
                        }
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .padding(metrics.outerPadding)
                } else {
                    HStack(spacing: metrics.splitSpacing) {
                        AppNavigationSidebar(
                            store: store,
                            fontManager: fontManager,
                            activeSection: $activeSection,
                            onOpenCustomSheet: onOpenCustomSheet,
                            onOpenFontSheet: onOpenFontSheet
                        )
                        .frame(width: metrics.navSidebarWidth)

                        ScrollView {
                            galleryBody.padding(metrics.sheetHorizontalPadding)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.surfacePaper)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusSheet, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    }
                    .padding(metrics.outerPadding)
                }
            }
            .background(Theme.bgLinen)
        }
        .sheet(item: $selectedRecordForDetail) { record in
            recordDetailSheet(record)
        }
    }

    private var galleryBody: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(l10n.galleryTitle)
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.gallerySub)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                if let exportMessage {
                    Text(exportMessage)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.sage)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.sageSoft)
                        .clipShape(Capsule())
                }
            }
            .padding(.bottom, 14)
            .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }

            if store.savedRecords.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.image")
                        .font(.system(size: 36))
                        .foregroundStyle(Theme.inkSubtle)
                    Text(l10n.emptyGalleryTitle)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                    Text(l10n.emptyGallerySub)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.inkSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 64)
                .background(Theme.surfaceSoft)
                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
            } else {
                // 전/후 비교 카드 (가장 오래된 기록 vs 가장 최근 기록)
                if store.savedRecords.count >= 2,
                   let latest = store.savedRecords.first,
                   let earliest = store.savedRecords.last {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            Text(l10n.compareBadge)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Theme.butterInk)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Theme.butter)
                                .clipShape(Capsule())
                            Text(l10n.compareHeading)
                                .font(.system(size: 14, weight: .heavy))
                                .foregroundStyle(Theme.inkPrimary)
                        }

                        HStack(spacing: 16) {
                            compareBox(label: l10n.firstRecordLabel, record: earliest, highlight: false)
                            compareBox(label: l10n.latestRecordLabel, record: latest, highlight: true)
                        }
                    }
                    .padding(18)
                    .background(Theme.surfaceSoft)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }

                // 전체 기록 그리드
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(l10n.allRecordsTitle) (\(store.savedRecords.count))")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.inkSecondary)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        ForEach(store.savedRecords) { record in
                            VStack(alignment: .leading, spacing: 10) {
                                if let image = store.loadRecordImage(for: record) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 124)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Theme.gridOuter, lineWidth: 1))
                                }

                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(record.createdAt, format: .dateTime.month().day().hour().minute())
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(Theme.inkPrimary)
                                        Text("\(record.fontName) · \(l10n.paperModeName(record.paperMode, practiceLanguage: store.practiceLanguage))")
                                            .font(.system(size: 11))
                                            .foregroundStyle(Theme.inkSecondary)
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    Button(l10n.open) {
                                        selectedRecordForDetail = record
                                    }
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(Theme.inkPrimary)
                                    .padding(.horizontal, 10)
                                    .frame(height: 28)
                                    .background(Theme.surfaceSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(14)
                            .background(Theme.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
                        }
                    }
                }
            }
        }
    }

    private func compareBox(label: String, record: SavedPracticeRecord, highlight: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(label) · \(record.createdAt, format: .dateTime.month().day())")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(highlight ? Theme.sage : Theme.inkSecondary)
                Spacer()
                Text(record.fontName)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.inkSubtle)
            }

            if let image = store.loadRecordImage(for: record) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 150)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(14)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(highlight ? Theme.sage : Theme.border, lineWidth: highlight ? 1.5 : 1)
        )
    }

    private func recordDetailSheet(_ record: SavedPracticeRecord) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(record.text)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.inkPrimary)
                    Text("\(record.createdAt, format: .dateTime.year().month().day().hour().minute()) · \(record.fontName)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.inkSecondary)
                }
                Spacer()
                if let image = store.loadRecordImage(for: record) {
                    Button(l10n.saveToPhotosCTA) {
                        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                        exportMessage = l10n.savedToPhotosMsg
                        selectedRecordForDetail = nil
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.surfacePaper)
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(Theme.sage)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .buttonStyle(.plain)
                }

                Button(l10n.delete) {
                    store.deleteRecord(record)
                    selectedRecordForDetail = nil
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.coral)
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(Theme.coralSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .buttonStyle(.plain)

                Button(l10n.close) {
                    selectedRecordForDetail = nil
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                .buttonStyle(.plain)
            }

            if let image = store.loadRecordImage(for: record) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
            }
        }
        .padding(24)
        .background(Theme.surfacePaper)
    }
}
