import Foundation
import SwiftUI
import UIKit

// MARK: - Practice & UI Languages
enum PracticeLanguage: String, Codable, CaseIterable, Identifiable {
    case korean = "ko"
    case english = "en"

    var id: String { rawValue }
}

enum UILanguagePreference: String, Codable, CaseIterable, Identifiable {
    case system = "system"
    case korean = "ko"
    case english = "en"

    var id: String { rawValue }

    var isEnglishResolved: Bool {
        switch self {
        case .korean: return false
        case .english: return true
        case .system:
            let preferred = Bundle.main.preferredLocalizations.first ?? Locale.preferredLanguages.first ?? "ko"
            return !preferred.lowercased().hasPrefix("ko")
        }
    }

    var shortLabel: String {
        switch self {
        case .system: return "Auto"
        case .korean: return "한국어"
        case .english: return "EN"
        }
    }
}

// MARK: - Navigation
enum AppSection: String, CaseIterable, Identifiable {
    case home
    case basics
    case sentences
    case longform
    case longformPractice
    case practice
    case history

    var id: String { rawValue }
}

// MARK: - Practice Content
enum PracticeCategory: String, Codable, CaseIterable, Identifiable {
    case basics = "기초 획 · 자모"
    case batchim = "받침 균형"
    case sentences = "실전 문장 · 필사"
    case custom = "직접 입력"

    var id: String { rawValue }
}

enum PracticeContentKind: String, Codable, CaseIterable, Identifiable {
    case proverb = "속담"
    case quote = "명언"
    case poetry = "시구"

    var id: String { rawValue }
}

struct PracticeSource: Codable, Hashable {
    var kind: PracticeContentKind
    var attribution: String
    var urlString: String?

    var url: URL? {
        guard let urlString else { return nil }
        return URL(string: urlString)
    }
}

struct PracticeItem: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var text: String
    var focusCharacters: [String]
    var category: PracticeCategory
    var subtitle: String
    var recommendedPaper: PaperLayoutMode
    var language: PracticeLanguage
    var source: PracticeSource?

    var contentLabel: String {
        source?.kind.rawValue ?? category.rawValue
    }

    init(
        id: String,
        title: String,
        text: String,
        focusCharacters: [String],
        category: PracticeCategory,
        subtitle: String,
        recommendedPaper: PaperLayoutMode,
        language: PracticeLanguage = .korean,
        source: PracticeSource? = nil
    ) {
        self.id = id
        self.title = title
        self.text = text
        self.focusCharacters = focusCharacters
        self.category = category
        self.subtitle = subtitle
        self.recommendedPaper = recommendedPaper
        self.language = language
        self.source = source
    }

    /// 언어에 맞춰 핵심 연습 글자(한글: 음절, 영어: 대·소문자 쌍 예 "Ww") 최대 N개 자동 추출
    static func extractFocusCharacters(from text: String, language: PracticeLanguage = .korean, maxCount: Int = 5) -> [String] {
        var result: [String] = []
        var seen = Set<String>()

        if language == .english {
            for scalar in text.unicodeScalars {
                let v = scalar.value
                let isLatin = (0x41...0x5A).contains(v) || (0x61...0x7A).contains(v)
                guard isLatin else { continue }
                let lower = String(scalar).lowercased()
                if !seen.contains(lower) {
                    seen.insert(lower)
                    result.append(lower.uppercased() + lower)
                    if result.count >= maxCount { break }
                }
            }
            return result.isEmpty ? ["Aa", "Bb", "Gg", "Yy"] : result
        }

        for scalar in text.unicodeScalars {
            let isHangul = (0xAC00...0xD7A3).contains(scalar.value) || (0x3131...0x318E).contains(scalar.value)
            guard isHangul else { continue }
            let charStr = String(scalar)
            if !seen.contains(charStr) {
                seen.insert(charStr)
                result.append(charStr)
                if result.count >= maxCount { break }
            }
        }
        return result.isEmpty ? ["글", "씨", "연", "습", "장"] : result
    }
}

// MARK: - Paper & Guide Modes
enum PaperLayoutMode: String, Codable, CaseIterable, Identifiable {
    case hybrid = "칸 + 문장"
    case gridOnly = "원고지 칸만"
    case linedOnly = "줄노트만"
    case blank = "빈 연습지"

    var id: String { rawValue }
}

enum GuideFlowMode: String, Codable, CaseIterable, Identifiable {
    case progressiveFade = "점점 흐리게"
    case uniform = "전체 동일"

    var id: String { rawValue }
}

// MARK: - Apple Pencil Tools
enum PenToolType: String, CaseIterable, Identifiable {
    case fountainPen = "만년필"
    case ballpoint = "볼펜"
    case pencil = "연필"
    case eraser = "지우개"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .fountainPen: return "pencil.tip"
        case .ballpoint: return "line.diagonal"
        case .pencil: return "pencil"
        case .eraser: return "eraser"
        }
    }
}

enum StrokeWidthOption: Int, CaseIterable, Identifiable {
    case thin = 0
    case medium = 1
    case thick = 2

    var id: Int { rawValue }

    var pointWidth: CGFloat {
        switch self {
        case .thin: return 2.2
        case .medium: return 4.4
        case .thick: return 7.6
        }
    }

    var dotDiameter: CGFloat {
        switch self {
        case .thin: return 6
        case .medium: return 9.5
        case .thick: return 13.5
        }
    }
}

enum InkColorOption: String, CaseIterable, Identifiable {
    case forest = "포레스트 그린"
    case charcoal = "먹색 차콜"
    case navy = "블루블랙"
    case terracotta = "테라코타"

    var id: String { rawValue }

    var hexValue: UInt {
        switch self {
        case .forest: return 0x2B5942
        case .charcoal: return 0x1F2621
        case .navy: return 0x2C3F69
        case .terracotta: return 0xC95B40
        }
    }

    var color: Color { Color(hex: hexValue) }
    var uiColor: UIColor { UIColor(hex: hexValue) }
}

// MARK: - Fonts
struct PracticeFont: Identifiable, Codable, Hashable {
    let id: String
    let displayName: String
    let postScriptName: String
    let styleTag: String
    let isBundled: Bool
    let fileName: String?
    let language: PracticeLanguage? // nil이면 공용(사용자 커스텀 폰트)

    init(
        id: String,
        displayName: String,
        postScriptName: String,
        styleTag: String,
        isBundled: Bool,
        fileName: String?,
        language: PracticeLanguage? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.postScriptName = postScriptName
        self.styleTag = styleTag
        self.isBundled = isBundled
        self.fileName = fileName
        self.language = language
    }
}

// MARK: - Saved History Record
struct SavedPracticeRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let createdAt: Date
    let title: String
    let text: String
    let fontName: String
    let paperMode: PaperLayoutMode
    let imageFileName: String
}
