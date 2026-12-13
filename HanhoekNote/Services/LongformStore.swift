import Foundation
import PencilKit
import SwiftUI
import UIKit

/// 긴 글 필사 전용 상태·자동저장·진행률 관리 스토어
@MainActor
final class LongformStore: ObservableObject {
    @Published private(set) var customWorks: [LongformWork] = []
    @Published private(set) var progressMap: [String: LongformWorkProgress] = [:]

    @Published var activeWork: LongformWork = LongformLibrary.koreanWorks[1] // 기본: 윤동주 「별 헤는 밤」
    @Published var activePageIndex: Int = 0
    @Published var writeMode: LongformWriteMode = .trace // 추천 기본: 따라쓰기
    @Published var lastAutoSavedAt: Date? = nil

    private static let customWorksKey = "hanhoek.longform.customWorks"
    private static let progressMapKey = "hanhoek.longform.progressMap"

    init() {
        loadCustomWorks()
        loadProgressMap()
    }

    func allWorks(for language: PracticeLanguage) -> [LongformWork] {
        let customs = customWorks.filter { $0.language == language }
        return LongformLibrary.works(for: language) + customs
    }

    func totalWorksCount(for language: PracticeLanguage) -> Int {
        allWorks(for: language).count
    }

    func completedWorksCount(for language: PracticeLanguage) -> Int {
        allWorks(for: language).filter { work in
            progress(for: work.id)?.isCompleted(totalPages: work.pages.count) == true
        }.count
    }

    func progress(for workID: String) -> LongformWorkProgress? {
        progressMap[workID]
    }

    /// 서재 상단 '이어 쓰기' 히어로에 띄울 가장 최근 진행 작품 (진행 이력이 없으면 추천 대표 작품 반환)
    func resumeCandidate(for language: PracticeLanguage) -> LongformWork {
        let pool = allWorks(for: language)
        let inProgress = pool
            .compactMap { work -> (LongformWork, LongformWorkProgress)? in
                guard let p = progressMap[work.id], !p.completedPageIDs.isEmpty else { return nil }
                return (work, p)
            }
            .sorted { $0.1.updatedAt > $1.1.updatedAt }

        if let active = inProgress.first(where: { !$0.1.isCompleted(totalPages: $0.0.pages.count) }) {
            return active.0
        }
        if let recent = inProgress.first {
            return recent.0
        }
        return language == .english
            ? (LongformLibrary.englishWorks.first ?? pool[0])
            : (LongformLibrary.koreanWorks.count > 1 ? LongformLibrary.koreanWorks[1] : pool[0])
    }

    func openWork(_ work: LongformWork, pageIndex: Int? = nil) {
        activeWork = work
        if let idx = pageIndex {
            activePageIndex = max(0, min(work.pages.count - 1, idx))
        } else if let saved = progressMap[work.id] {
            activePageIndex = max(0, min(work.pages.count - 1, saved.lastPageIndex))
            writeMode = saved.lastWriteMode
        } else {
            activePageIndex = 0
            writeMode = .trace
        }
        lastAutoSavedAt = progressMap[work.id]?.updatedAt
    }

    func addCustomWork(title: String, rawText: String, fallbackLanguage: PracticeLanguage) -> LongformWork {
        let newWork = LongformWork.makeCustomWork(title: title, rawText: rawText, fallbackLanguage: fallbackLanguage)
        customWorks.insert(newWork, at: 0)
        persistCustomWorks()
        openWork(newWork, pageIndex: 0)
        return newWork
    }

    func deleteCustomWork(_ work: LongformWork) {
        guard work.isCustom else { return }
        for page in work.pages {
            try? FileManager.default.removeItem(at: drawingURL(workID: work.id, pageID: page.id))
            try? FileManager.default.removeItem(at: snapshotURL(workID: work.id, pageID: page.id))
        }
        customWorks.removeAll(where: { $0.id == work.id })
        progressMap.removeValue(forKey: work.id)
        persistCustomWorks()
        persistProgressMap()
    }

    // MARK: - Per-Page PKDrawing & Snapshot Persistence
    private var drawingsDir: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("LongformDrawings", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var snapshotsDir: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("LongformSnapshots", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func safeKey(workID: String, pageID: String) -> String {
        let combined = "\(workID)__\(pageID)"
        return combined.replacingOccurrences(of: "/", with: "_")
    }

    private func drawingURL(workID: String, pageID: String) -> URL {
        drawingsDir.appendingPathComponent("\(safeKey(workID: workID, pageID: pageID)).drawing")
    }

    private func snapshotURL(workID: String, pageID: String) -> URL {
        snapshotsDir.appendingPathComponent("\(safeKey(workID: workID, pageID: pageID)).png")
    }

    func loadDrawing(workID: String, pageID: String) -> PKDrawing {
        let url = drawingURL(workID: workID, pageID: pageID)
        guard let data = try? Data(contentsOf: url),
              let drawing = try? PKDrawing(data: data) else {
            return PKDrawing()
        }
        return drawing
    }

    func loadSnapshotImage(workID: String, pageID: String) -> UIImage? {
        let url = snapshotURL(workID: workID, pageID: pageID)
        return UIImage(contentsOfFile: url.path)
    }

    /// 현재 페이지의 Apple Pencil 스트로크와 썸네일을 자동 저장하고 진행률을 갱신
    func savePageState(
        work: LongformWork,
        pageIndex: Int,
        drawing: PKDrawing,
        snapshotImage: UIImage?,
        fontName: String
    ) {
        guard work.pages.indices.contains(pageIndex) else { return }
        let page = work.pages[pageIndex]
        let drawURL = drawingURL(workID: work.id, pageID: page.id)
        let snapURL = snapshotURL(workID: work.id, pageID: page.id)

        let hasStrokes = !drawing.strokes.isEmpty
        if hasStrokes {
            try? drawing.dataRepresentation().write(to: drawURL)
            if let snapshotImage, let png = snapshotImage.pngData() {
                try? png.write(to: snapURL)
            }
        } else {
            try? FileManager.default.removeItem(at: drawURL)
            try? FileManager.default.removeItem(at: snapURL)
        }

        var prog = progressMap[work.id] ?? LongformWorkProgress(
            workID: work.id,
            lastPageIndex: pageIndex,
            completedPageIDs: [],
            updatedAt: Date(),
            lastFontName: fontName,
            lastWriteMode: writeMode
        )

        prog.lastPageIndex = pageIndex
        prog.updatedAt = Date()
        prog.lastFontName = fontName
        prog.lastWriteMode = writeMode

        if hasStrokes {
            if !prog.completedPageIDs.contains(page.id) {
                prog.completedPageIDs.append(page.id)
            }
        } else {
            prog.completedPageIDs.removeAll(where: { $0 == page.id })
        }

        progressMap[work.id] = prog
        lastAutoSavedAt = prog.updatedAt
        persistProgressMap()
    }

    func clearPageState(work: LongformWork, pageIndex: Int, fontName: String) {
        savePageState(work: work, pageIndex: pageIndex, drawing: PKDrawing(), snapshotImage: nil, fontName: fontName)
    }

    func resetWorkProgress(_ work: LongformWork) {
        for page in work.pages {
            try? FileManager.default.removeItem(at: drawingURL(workID: work.id, pageID: page.id))
            try? FileManager.default.removeItem(at: snapshotURL(workID: work.id, pageID: page.id))
        }
        progressMap.removeValue(forKey: work.id)
        persistProgressMap()
    }

    /// 작품의 저장된 모든 페이지 이미지를 사진 앱에 일괄 저장
    func exportAllPagesToPhotos(for work: LongformWork) -> Int {
        var exportedCount = 0
        for page in work.pages {
            if let img = loadSnapshotImage(workID: work.id, pageID: page.id) {
                UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                exportedCount += 1
            }
        }
        return exportedCount
    }

    // MARK: - Persistence Helpers
    private func loadCustomWorks() {
        guard let data = UserDefaults.standard.data(forKey: Self.customWorksKey),
              let decoded = try? JSONDecoder().decode([LongformWork].self, from: data) else {
            return
        }
        self.customWorks = decoded
    }

    private func persistCustomWorks() {
        if let data = try? JSONEncoder().encode(customWorks) {
            UserDefaults.standard.set(data, forKey: Self.customWorksKey)
        }
    }

    private func loadProgressMap() {
        guard let data = UserDefaults.standard.data(forKey: Self.progressMapKey),
              let decoded = try? JSONDecoder().decode([String: LongformWorkProgress].self, from: data) else {
            return
        }
        self.progressMap = decoded
    }

    private func persistProgressMap() {
        if let data = try? JSONEncoder().encode(progressMap) {
            UserDefaults.standard.set(data, forKey: Self.progressMapKey)
        }
    }
}
