import Foundation
import SwiftUI
import UIKit

@MainActor
final class PracticeStore: ObservableObject {
    @Published var practiceLanguage: PracticeLanguage {
        didSet {
            UserDefaults.standard.set(practiceLanguage.rawValue, forKey: Self.practiceLangKey)
        }
    }
    @Published var uiLanguagePref: UILanguagePreference {
        didSet {
            UserDefaults.standard.set(uiLanguagePref.rawValue, forKey: Self.uiLangKey)
        }
    }

    @Published var currentItem: PracticeItem
    @Published var paperMode: PaperLayoutMode = .hybrid
    @Published var guideFlowMode: GuideFlowMode = .progressiveFade
    @Published var fontSize: Double = 36
    @Published var guideOpacity: Double = 0.28
    @Published var isCompareOverlayOn: Bool = false

    // Apple Pencil 도구 상태 (기본: 펜슬 전용 → 손가락으로 자연스럽게 스크롤 + 손바닥 터치 무시!)
    @Published var selectedTool: PenToolType = .fountainPen {
        didSet {
            if oldValue != selectedTool {
                previousTool = oldValue
            }
            if selectedTool != .eraser {
                lastDrawingTool = selectedTool
            }
        }
    }
    private(set) var lastDrawingTool: PenToolType = .fountainPen
    private(set) var previousTool: PenToolType = .eraser
    @Published var selectedStrokeWidth: StrokeWidthOption = .medium
    @Published var selectedInkColor: InkColorOption = .forest
    @Published var isPencilOnly: Bool = true

    // 사용자 저장 데이터
    @Published private(set) var customItems: [PracticeItem] = []
    @Published private(set) var savedRecords: [SavedPracticeRecord] = []

    private static let practiceLangKey = "hanhoek.practiceLanguage"
    private static let uiLangKey = "hanhoek.uiLanguagePref"
    private static let customItemsKey = "hanhoek.customItems"
    private static let savedRecordsKey = "hanhoek.savedRecords"

    var l10n: L10n {
        L10n(isEnglish: UILanguagePreference.system.isEnglishResolved)
    }

    init() {
        self.uiLanguagePref = .system

        let defaultPracticeLang: PracticeLanguage = UILanguagePreference.system.isEnglishResolved ? .english : .korean
        let savedPractice = UserDefaults.standard.string(forKey: Self.practiceLangKey).flatMap(PracticeLanguage.init(rawValue:)) ?? defaultPracticeLang
        self.practiceLanguage = savedPractice
        self.currentItem = PracticeCurriculum.featured(for: savedPractice)

        loadCustomItems()
        loadSavedRecords()
    }

    /// Apple Pencil 더블탭: 지우개 ↔ 직전 필기 펜 전환
    func toggleEraserForPencilTap() {
        if selectedTool == .eraser {
            selectedTool = lastDrawingTool
        } else {
            selectedTool = .eraser
        }
    }

    /// Apple Pencil 더블탭: 직전 도구와 전환
    func togglePreviousToolForPencilTap() {
        selectedTool = previousTool
    }

    /// Apple Pencil 더블탭(색상 팔레트 설정 시): 다음 잉크 색상으로 순환
    func cycleInkColorForPencilTap() {
        let all = InkColorOption.allCases
        if let idx = all.firstIndex(of: selectedInkColor) {
            selectedInkColor = all[(idx + 1) % all.count]
        }
        if selectedTool == .eraser {
            selectedTool = lastDrawingTool
        }
    }

    var streakDays: Int {
        guard !savedRecords.isEmpty else { return 0 }
        let cal = Calendar.current
        let uniqueDays = Set(savedRecords.map { cal.startOfDay(for: $0.createdAt) })
        return uniqueDays.count
    }

    func switchPracticeLanguage(_ newLang: PracticeLanguage) {
        guard practiceLanguage != newLang else { return }
        practiceLanguage = newLang
        if currentItem.language != newLang {
            currentItem = PracticeCurriculum.featured(for: newLang)
            isCompareOverlayOn = false
        }
    }

    func startPractice(with item: PracticeItem, overridePaperMode: PaperLayoutMode? = nil) {
        practiceLanguage = item.language
        currentItem = item
        if let mode = overridePaperMode {
            paperMode = mode
        } else {
            paperMode = item.recommendedPaper
        }
        isCompareOverlayOn = false
    }

    /// 현재 연습 언어의 다음 연습 문장으로 순환 이동
    func moveToNextPracticeItem() {
        let lang = practiceLanguage
        let pool: [PracticeItem]
        switch currentItem.category {
        case .basics:
            pool = PracticeCurriculum.basicsItems(for: lang)
        case .batchim:
            pool = PracticeCurriculum.secondaryItems(for: lang)
        case .sentences:
            pool = PracticeCurriculum.sentenceItems(for: lang)
        case .custom:
            let langCustoms = customItems.filter { $0.language == lang }
            pool = langCustoms.count > 1 ? langCustoms : PracticeCurriculum.sentenceItems(for: lang)
        }

        if let idx = pool.firstIndex(where: { $0.id == currentItem.id }) {
            let nextIdx = (idx + 1) % pool.count
            currentItem = pool[nextIdx]
        } else if let first = pool.first {
            currentItem = first
        }
        isCompareOverlayOn = false
    }

    func applyCustomSentence(text: String, focusCharacters: [String]) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // 한글 포함 여부로 자동 언어 추론 (없으면 현재 선택 언어 유지)
        let hasHangul = trimmed.unicodeScalars.contains { (0xAC00...0xD7A3).contains($0.value) || (0x3131...0x318E).contains($0.value) }
        let hasLatin = trimmed.unicodeScalars.contains { (0x41...0x5A).contains($0.value) || (0x61...0x7A).contains($0.value) }
        let resolvedLang: PracticeLanguage = hasHangul ? .korean : (hasLatin ? .english : practiceLanguage)

        let chars = focusCharacters.isEmpty
            ? PracticeItem.extractFocusCharacters(from: trimmed, language: resolvedLang)
            : focusCharacters

        let shortTitle = trimmed.count > 18 ? String(trimmed.prefix(18)) + "…" : trimmed
        let newItem = PracticeItem(
            id: "custom-\(UUID().uuidString)",
            title: shortTitle,
            text: trimmed,
            focusCharacters: chars,
            category: .custom,
            subtitle: resolvedLang == .english ? "Custom English prompt" : "직접 입력한 문장 · 자유 연습",
            recommendedPaper: paperMode,
            language: resolvedLang
        )

        customItems.removeAll(where: { $0.text == trimmed })
        customItems.insert(newItem, at: 0)
        if customItems.count > 20 {
            customItems = Array(customItems.prefix(20))
        }
        saveCustomItems()
        practiceLanguage = resolvedLang
        currentItem = newItem
    }

    // MARK: - Save & Load Practice Snapshot Records
    private var recordsDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("SavedRecords", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func savePracticeRecord(image: UIImage, fontName: String) {
        let id = UUID()
        let fileName = "\(id.uuidString).png"
        let url = recordsDirectory.appendingPathComponent(fileName)

        guard let pngData = image.pngData() else { return }
        do {
            try pngData.write(to: url)
            let record = SavedPracticeRecord(
                id: id,
                createdAt: Date(),
                title: currentItem.title,
                text: currentItem.text,
                fontName: fontName,
                paperMode: paperMode,
                imageFileName: fileName
            )
            savedRecords.insert(record, at: 0)
            persistSavedRecords()
        } catch {
            print("Failed to save practice image: \(error)")
        }
    }

    func loadRecordImage(for record: SavedPracticeRecord) -> UIImage? {
        let url = recordsDirectory.appendingPathComponent(record.imageFileName)
        return UIImage(contentsOfFile: url.path)
    }

    func deleteRecord(_ record: SavedPracticeRecord) {
        let url = recordsDirectory.appendingPathComponent(record.imageFileName)
        try? FileManager.default.removeItem(at: url)
        savedRecords.removeAll(where: { $0.id == record.id })
        persistSavedRecords()
    }

    private func loadCustomItems() {
        guard let data = UserDefaults.standard.data(forKey: Self.customItemsKey),
              let decoded = try? JSONDecoder().decode([PracticeItem].self, from: data) else {
            return
        }
        self.customItems = decoded
    }

    private func saveCustomItems() {
        if let data = try? JSONEncoder().encode(customItems) {
            UserDefaults.standard.set(data, forKey: Self.customItemsKey)
        }
    }

    private func loadSavedRecords() {
        guard let data = UserDefaults.standard.data(forKey: Self.savedRecordsKey),
              let decoded = try? JSONDecoder().decode([SavedPracticeRecord].self, from: data) else {
            return
        }
        self.savedRecords = decoded
    }

    private func persistSavedRecords() {
        if let data = try? JSONEncoder().encode(savedRecords) {
            UserDefaults.standard.set(data, forKey: Self.savedRecordsKey)
        }
    }
}
