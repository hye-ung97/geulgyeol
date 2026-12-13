import Foundation

/// 긴 글 필사 장르
enum LongformGenre: String, Codable, CaseIterable, Identifiable {
    case poetry = "시 전문"
    case essay = "수필 · 산문"
    case fiction = "단편소설"
    case custom = "내 긴 글"

    var id: String { rawValue }
}

/// 긴 글 필사 방식 (추천 기본: 따라쓰기 / 선택: 보고 쓰기)
enum LongformWriteMode: String, Codable, CaseIterable, Identifiable {
    case trace = "따라쓰기"
    case copy = "보고 쓰기"

    var id: String { rawValue }
}

/// 긴 글의 한 페이지 (시 1연 또는 산문 1문단)
struct LongformPage: Identifiable, Codable, Hashable {
    let id: String
    var label: String         // 예: "1연", "2문단"
    var lines: [String]       // 줄 단위 원문 (시는 행갈이 유지, 산문은 문장/줄 단위)

    var fullText: String {
        lines.joined(separator: "\n")
    }

    var previewLine: String {
        lines.first ?? ""
    }

    var characterCount: Int {
        fullText.filter { !$0.isWhitespace && !$0.isNewline }.count
    }
}

/// 긴 글 필사 작품 모델
struct LongformWork: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var author: String
    var sourceLabel: String
    var sourceURL: String?
    var genre: LongformGenre
    var language: PracticeLanguage
    var estimatedMinutes: Int
    var pages: [LongformPage]
    var isCustom: Bool

    var totalCharacters: Int {
        pages.reduce(0) { $0 + $1.characterCount }
    }

    var excerpt: String {
        let firstTwo = pages.first?.lines.prefix(2).joined(separator: "\n") ?? ""
        return firstTwo
    }

    /// 사용자가 붙여넣은 긴 텍스트를 연/문단 단위 페이지로 자동 분할
    static func makeCustomWork(title: String, rawText: String, fallbackLanguage: PracticeLanguage) -> LongformWork {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasHangul = trimmed.unicodeScalars.contains { (0xAC00...0xD7A3).contains($0.value) || (0x3131...0x318E).contains($0.value) }
        let hasLatin = trimmed.unicodeScalars.contains { (0x41...0x5A).contains($0.value) || (0x61...0x7A).contains($0.value) }
        let resolvedLang: PracticeLanguage = hasHangul ? .korean : (hasLatin ? .english : fallbackLanguage)

        // 빈 줄 기준으로 먼저 문단/연 분리
        let rawBlocks = trimmed
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var builtPages: [LongformPage] = []

        if rawBlocks.count >= 2 {
            for (idx, block) in rawBlocks.enumerated() {
                let lines = block
                    .components(separatedBy: .newlines)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty }
                let chunks = splitLinesIntoPages(lines, maxCharsPerPage: resolvedLang == .english ? 210 : 120)
                for chunk in chunks {
                    let pageNum = builtPages.count + 1
                    builtPages.append(LongformPage(
                        id: "p-\(pageNum)-\(idx)",
                        label: resolvedLang == .english ? "Part \(pageNum)" : "\(pageNum)문단",
                        lines: chunk
                    ))
                }
            }
        } else {
            let lines = trimmed
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }

            let sentencesOrLines: [String]
            if lines.count == 1 && trimmed.count > (resolvedLang == .english ? 160 : 90) {
                sentencesOrLines = splitIntoSentences(trimmed)
            } else {
                sentencesOrLines = lines
            }

            let chunks = splitLinesIntoPages(sentencesOrLines, maxCharsPerPage: resolvedLang == .english ? 200 : 110)
            for (idx, chunk) in chunks.enumerated() {
                let pageNum = idx + 1
                builtPages.append(LongformPage(
                    id: "p-\(pageNum)",
                    label: resolvedLang == .english ? "Part \(pageNum)" : "\(pageNum)문단",
                    lines: chunk
                ))
            }
        }

        if builtPages.isEmpty {
            builtPages = [LongformPage(id: "p-1", label: resolvedLang == .english ? "Part 1" : "1문단", lines: [trimmed])]
        }

        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let derivedTitle = cleanTitle.isEmpty
            ? String((builtPages.first?.previewLine ?? "내 긴 글").prefix(18))
            : cleanTitle
        let charTotal = builtPages.reduce(0) { $0 + $1.characterCount }
        let minutes = max(3, Int(ceil(Double(charTotal) / 45.0)))

        return LongformWork(
            id: "custom-lf-\(UUID().uuidString)",
            title: derivedTitle,
            author: resolvedLang == .english ? "My Custom Text" : "내가 추가한 긴 글",
            sourceLabel: resolvedLang == .english ? "Personal Note" : "직접 붙여넣기",
            sourceURL: nil,
            genre: .custom,
            language: resolvedLang,
            estimatedMinutes: minutes,
            pages: builtPages,
            isCustom: true
        )
    }

    private static func splitIntoSentences(_ text: String) -> [String] {
        var result: [String] = []
        var current = ""
        for ch in text {
            current.append(ch)
            if ch == "." || ch == "?" || ch == "!" || ch == "。" {
                let trimmed = current.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { result.append(trimmed) }
                current = ""
            }
        }
        let leftover = current.trimmingCharacters(in: .whitespaces)
        if !leftover.isEmpty { result.append(leftover) }
        return result.isEmpty ? [text] : result
    }

    private static func splitLinesIntoPages(_ lines: [String], maxCharsPerPage: Int) -> [[String]] {
        var pages: [[String]] = []
        var current: [String] = []
        var charSum = 0

        for line in lines {
            if !current.isEmpty && (charSum + line.count > maxCharsPerPage || current.count >= 5) {
                pages.append(current)
                current = [line]
                charSum = line.count
            } else {
                current.append(line)
                charSum += line.count
            }
        }
        if !current.isEmpty {
            pages.append(current)
        }
        return pages
    }
}

/// 작품별 진행 상태 및 자동 저장 메타데이터
struct LongformWorkProgress: Codable, Hashable {
    var workID: String
    var lastPageIndex: Int
    var completedPageIDs: [String]
    var updatedAt: Date
    var lastFontName: String
    var lastWriteMode: LongformWriteMode

    func completionRatio(totalPages: Int) -> Double {
        guard totalPages > 0 else { return 0 }
        return min(1.0, Double(completedPageIDs.count) / Double(totalPages))
    }

    func isCompleted(totalPages: Int) -> Bool {
        totalPages > 0 && completedPageIDs.count >= totalPages
    }
}
