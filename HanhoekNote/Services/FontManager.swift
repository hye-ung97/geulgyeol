import CoreText
import Foundation
import SwiftUI
import UIKit

@MainActor
final class FontManager: ObservableObject {
    @Published private(set) var koreanBundledFonts: [PracticeFont] = []
    @Published private(set) var englishBundledFonts: [PracticeFont] = []
    @Published private(set) var customFonts: [PracticeFont] = []

    @Published private(set) var recentKoreanIDs: [String] = []
    @Published private(set) var recentEnglishIDs: [String] = []

    @Published var selectedKoreanFontID: String {
        didSet {
            UserDefaults.standard.set(selectedKoreanFontID, forKey: Self.selectedKoreanKey)
            recordRecent(selectedKoreanFontID, for: .korean)
        }
    }

    @Published var selectedEnglishFontID: String {
        didSet {
            UserDefaults.standard.set(selectedEnglishFontID, forKey: Self.selectedEnglishKey)
            recordRecent(selectedEnglishFontID, for: .english)
        }
    }

    @Published var lastErrorMessage: String?

    private static let selectedKoreanKey = "hanhoek.selectedFontID"
    private static let selectedEnglishKey = "hanhoek.selectedEnglishFontID"
    private static let recentKoreanKey = "hanhoek.recentFontIDs"
    private static let recentEnglishKey = "hanhoek.recentEnglishFontIDs"
    private static let customFontsMetaKey = "hanhoek.customFontsMeta"

    var totalFontCount: Int {
        koreanBundledFonts.count + englishBundledFonts.count + customFonts.count
    }

    func bundledFonts(for language: PracticeLanguage) -> [PracticeFont] {
        language == .english ? englishBundledFonts : koreanBundledFonts
    }

    func allFonts(for language: PracticeLanguage) -> [PracticeFont] {
        bundledFonts(for: language) + customFonts
    }

    func selectedFont(for language: PracticeLanguage) -> PracticeFont {
        let targetID = language == .english ? selectedEnglishFontID : selectedKoreanFontID
        let pool = allFonts(for: language)
        return pool.first(where: { $0.id == targetID }) ?? pool.first ?? PracticeFont(
            id: "system-fallback",
            displayName: language == .english ? "System Default" : "시스템 기본",
            postScriptName: "",
            styleTag: "Default",
            isBundled: true,
            fileName: nil,
            language: language
        )
    }

    func selectFont(_ font: PracticeFont, for language: PracticeLanguage) {
        if language == .english {
            selectedEnglishFontID = font.id
        } else {
            selectedKoreanFontID = font.id
        }
    }

    func quickSwitchCandidates(for language: PracticeLanguage) -> [PracticeFont] {
        let currentID = selectedFont(for: language).id
        let pool = allFonts(for: language)
        let recents = language == .english ? recentEnglishIDs : recentKoreanIDs

        var result: [PracticeFont] = []
        var seen = Set<String>([currentID])

        for id in recents {
            if !seen.contains(id), let f = pool.first(where: { $0.id == id }) {
                result.append(f)
                seen.insert(id)
                if result.count >= 3 { return result }
            }
        }
        for f in pool where !seen.contains(f.id) {
            result.append(f)
            seen.insert(f.id)
            if result.count >= 3 { break }
        }
        return result
    }

    init() {
        self.selectedKoreanFontID = UserDefaults.standard.string(forKey: Self.selectedKoreanKey) ?? "bundled-gowun-batang"
        self.selectedEnglishFontID = UserDefaults.standard.string(forKey: Self.selectedEnglishKey) ?? "en-dancing-script"

        self.recentKoreanIDs = UserDefaults.standard.stringArray(forKey: Self.recentKoreanKey) ?? [
            "bundled-nanum-pen",
            "bundled-gaegu",
            "bundled-nanum-brush"
        ]
        self.recentEnglishIDs = UserDefaults.standard.stringArray(forKey: Self.recentEnglishKey) ?? [
            "en-caveat",
            "en-patrick-hand",
            "en-sacramento"
        ]

        registerBundledFonts()
        loadAndRegisterCustomFonts()
    }

    func swiftUIFont(for font: PracticeFont, size: CGFloat) -> Font {
        if font.postScriptName.isEmpty {
            return .system(size: size, weight: .regular)
        }
        return .custom(font.postScriptName, size: size)
    }

    private func recordRecent(_ id: String, for language: PracticeLanguage) {
        if language == .english {
            recentEnglishIDs.removeAll(where: { $0 == id })
            recentEnglishIDs.insert(id, at: 0)
            if recentEnglishIDs.count > 8 { recentEnglishIDs = Array(recentEnglishIDs.prefix(8)) }
            UserDefaults.standard.set(recentEnglishIDs, forKey: Self.recentEnglishKey)
        } else {
            recentKoreanIDs.removeAll(where: { $0 == id })
            recentKoreanIDs.insert(id, at: 0)
            if recentKoreanIDs.count > 8 { recentKoreanIDs = Array(recentKoreanIDs.prefix(8)) }
            UserDefaults.standard.set(recentKoreanIDs, forKey: Self.recentKoreanKey)
        }
    }

    // MARK: - Bundled OFL Fonts (Korean 13 + English 8)
    private func registerBundledFonts() {
        let koSpecs: [(id: String, file: String, name: String, tag: String)] = [
            ("bundled-gowun-batang", "GowunBatang-Regular.ttf", "고운바탕 손글씨", "정갈한 명조 · OFL"),
            ("bundled-nanum-pen", "NanumPenScript-Regular.ttf", "나눔손글씨 펜", "자연스러운 펜글씨 · OFL"),
            ("bundled-gaegu", "Gaegu-Regular.ttf", "개구체", "또박또박 편안한 펜글씨 · OFL"),
            ("bundled-nanum-brush", "NanumBrushScript-Regular.ttf", "나눔손글씨 붓", "필압 강약 붓펜 · OFL"),
            ("bundled-cute-font", "CuteFont-Regular.ttf", "큐트폰트", "가늘고 여리여리 펜글씨 · OFL"),
            ("bundled-hi-melody", "HiMelody-Regular.ttf", "하이멜로디", "경쾌한 아기자기 펜글씨 · OFL"),
            ("bundled-gamja-flower", "GamjaFlower-Regular.ttf", "감자꽃체", "따뜻한 일기장 손글씨 · OFL"),
            ("bundled-dongle", "Dongle-Regular.ttf", "동글체", "둥근 정자 손글씨 · OFL"),
            ("bundled-yeon-sung", "YeonSung-Regular.ttf", "연성체", "단아한 캘리 붓글씨 · OFL"),
            ("bundled-grandiflora", "GrandifloraOne-Regular.ttf", "능소화체", "우아한 세필 필사 · OFL"),
            ("bundled-poor-story", "PoorStory-Regular.ttf", "서툰이야기", "아날로그 동화 손글씨 · OFL"),
            ("bundled-gowun-dodum", "GowunDodum-Regular.ttf", "고운돋움 정자체", "또박또박 정자체 · OFL"),
            ("bundled-nanum-myeongjo", "NanumMyeongjo-Regular.ttf", "나눔명조 필사체", "단정한 필사 명조 · OFL")
        ]

        let enSpecs: [(id: String, file: String, name: String, tag: String)] = [
            ("en-dancing-script", "DancingScript.ttf", "Dancing Script", "Cursive · OFL"),
            ("en-caveat", "Caveat.ttf", "Caveat", "Print · OFL"),
            ("en-patrick-hand", "PatrickHand-Regular.ttf", "Patrick Hand", "Neat Print · OFL"),
            ("en-sacramento", "Sacramento-Regular.ttf", "Sacramento", "Monoline Cursive · OFL"),
            ("en-kalam", "Kalam-Regular.ttf", "Kalam", "Journal Print · OFL"),
            ("en-parisienne", "Parisienne-Regular.ttf", "Parisienne", "Vintage Cursive · OFL"),
            ("en-architects", "ArchitectsDaughter-Regular.ttf", "Architects Daughter", "Study Print · OFL"),
            ("en-great-vibes", "GreatVibes-Regular.ttf", "Great Vibes", "Calligraphy · OFL")
        ]

        self.koreanBundledFonts = loadSpecs(koSpecs, language: .korean)
        self.englishBundledFonts = loadSpecs(enSpecs, language: .english)
    }

    private func loadSpecs(
        _ specs: [(id: String, file: String, name: String, tag: String)],
        language: PracticeLanguage
    ) -> [PracticeFont] {
        var loaded: [PracticeFont] = []
        for spec in specs {
            let baseName = (spec.file as NSString).deletingPathExtension
            let ext = (spec.file as NSString).pathExtension
            if let url = Bundle.main.url(forResource: baseName, withExtension: ext)
                ?? Bundle.main.url(forResource: baseName, withExtension: ext, subdirectory: "Fonts") {
                let psName = registerFontAndGetPostScriptName(at: url) ?? baseName
                loaded.append(
                    PracticeFont(
                        id: spec.id,
                        displayName: spec.name,
                        postScriptName: psName,
                        styleTag: spec.tag,
                        isBundled: true,
                        fileName: spec.file,
                        language: language
                    )
                )
            }
        }
        return loaded
    }

    // MARK: - Custom User Fonts (.ttf / .otf)
    private var customFontsDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("CustomFonts", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func loadAndRegisterCustomFonts() {
        guard let data = UserDefaults.standard.data(forKey: Self.customFontsMetaKey),
              let saved = try? JSONDecoder().decode([PracticeFont].self, from: data) else {
            return
        }

        var valid: [PracticeFont] = []
        for font in saved {
            guard let fileName = font.fileName else { continue }
            let fileURL = customFontsDirectory.appendingPathComponent(fileName)
            guard FileManager.default.fileExists(atPath: fileURL.path) else { continue }
            _ = registerFontAndGetPostScriptName(at: fileURL)
            valid.append(font)
        }
        self.customFonts = valid
    }

    private func saveCustomFontsMeta() {
        if let data = try? JSONEncoder().encode(customFonts) {
            UserDefaults.standard.set(data, forKey: Self.customFontsMetaKey)
        }
    }

    func importCustomFont(from sourceURL: URL, activeLanguage: PracticeLanguage) {
        lastErrorMessage = nil
        let didStartAccess = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let ext = sourceURL.pathExtension.lowercased()
        guard ext == "ttf" || ext == "otf" else {
            lastErrorMessage = ".ttf 또는 .otf 파일만 불러올 수 있습니다. (.ttf / .otf only)"
            return
        }

        let cleanName = sourceURL.lastPathComponent
        let destURL = customFontsDirectory.appendingPathComponent(cleanName)

        do {
            if FileManager.default.fileExists(atPath: destURL.path) {
                try FileManager.default.removeItem(at: destURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destURL)

            guard let psName = registerFontAndGetPostScriptName(at: destURL) else {
                try? FileManager.default.removeItem(at: destURL)
                lastErrorMessage = "폰트 파일을 읽을 수 없습니다. (Unable to read font file)"
                return
            }

            let display = (cleanName as NSString).deletingPathExtension
            let newFont = PracticeFont(
                id: "custom-\(UUID().uuidString)",
                displayName: display,
                postScriptName: psName,
                styleTag: "Custom",
                isBundled: false,
                fileName: cleanName,
                language: nil
            )
            customFonts.removeAll(where: { $0.fileName == cleanName })
            customFonts.insert(newFont, at: 0)
            saveCustomFontsMeta()
            selectFont(newFont, for: activeLanguage)
        } catch {
            lastErrorMessage = "Error: \(error.localizedDescription)"
        }
    }

    func deleteCustomFont(_ font: PracticeFont) {
        guard !font.isBundled else { return }
        if let fileName = font.fileName {
            let fileURL = customFontsDirectory.appendingPathComponent(fileName)
            CTFontManagerUnregisterFontsForURL(fileURL as CFURL, .process, nil)
            try? FileManager.default.removeItem(at: fileURL)
        }
        customFonts.removeAll(where: { $0.id == font.id })
        saveCustomFontsMeta()
        if selectedKoreanFontID == font.id, let fallback = koreanBundledFonts.first {
            selectedKoreanFontID = fallback.id
        }
        if selectedEnglishFontID == font.id, let fallback = englishBundledFonts.first {
            selectedEnglishFontID = fallback.id
        }
    }

    private func registerFontAndGetPostScriptName(at url: URL) -> String? {
        guard let dataProvider = CGDataProvider(url: url as CFURL),
              let cgFont = CGFont(dataProvider),
              let postScriptName = cgFont.postScriptName as String? else {
            return nil
        }

        var error: Unmanaged<CFError>?
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        return postScriptName
    }
}
