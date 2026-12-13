import SwiftUI
import UIKit

/// .doan/assets/tokens.css 기준 디자인 토큰 1:1 매핑
enum Theme {
    // MARK: - Surface & Paper
    static let bgLinen = Color(hex: 0xEBEFE7)
    static let surfacePaper = Color(hex: 0xFCFBF7)
    static let surfaceCard = Color(hex: 0xFFFFFF)
    static let surfaceSoft = Color(hex: 0xF3F5EE)

    // MARK: - Borders & Paper Grid
    static let border = Color(hex: 0xD4DDD1)
    static let borderStrong = Color(hex: 0xC2CEBF)
    static let gridOuter = Color(hex: 0xC8D5C7)
    static let gridInner = Color(hex: 0xDDE7DC)
    static let ruleLine = Color(hex: 0xC9D5C8)
    static let ruleMid = Color(hex: 0xE4ECE3)

    // MARK: - Ink & Text
    static let inkPrimary = Color(hex: 0x1F2621)
    static let inkSecondary = Color(hex: 0x556359)
    static let inkSubtle = Color(hex: 0x7B8A7F)

    // MARK: - Brand & Semantic Accents
    static let sage = Color(hex: 0x2B5942)
    static let sageSoft = Color(hex: 0xE3EEE7)
    static let sageTrack = Color(hex: 0xDFEAE2)

    static let coral = Color(hex: 0xC95B40)
    static let coralSoft = Color(hex: 0xFCECE7)
    static let coralBorder = Color(hex: 0xEBB5A6)

    static let butter = Color(hex: 0xFAF0CE)
    static let butterInk = Color(hex: 0x6A5212)

    // MARK: - Radii
    static let radiusSheet: CGFloat = 22
    static let radiusWidget: CGFloat = 18
    static let radiusCell: CGFloat = 15
    static let radiusControl: CGFloat = 11
}

/// iPad mini(744x1133) · 11인치(834x1194) · 13인치(1032x1376) 가로/세로 통합 반응형 규격
/// + Split View · Slide Over · 창 크기 조절로 좁아진 창(최소 320pt)까지 대응
struct AdaptiveLayoutMetrics {
    let size: CGSize

    var isPortrait: Bool { size.height > size.width }

    /// 사이드바 + 본문 2단 배치는 가로로 넉넉한 창에서만 쓴다. 그 밖에는 상단 바 + 본문 세로 배치.
    /// (기기 방향이 아니라 창 크기로 정한다: 가로로 긴 작은 창에서 사이드바가 본문을 밀어내지 않도록)
    var usesStackedLayout: Bool { isPortrait || size.width < 1000 }

    /// Slide Over · 1/3 Split View 등 좁은 창: 버튼 줄은 여러 줄로, 카드는 한 칸으로 쌓는다
    var isCompactWidth: Bool { size.width < 640 }
    var longEdge: CGFloat { max(size.width, size.height) }
    var shortEdge: CGFloat { min(size.width, size.height) }

    /// mini (< 1160), 11인치 (1160..<1300), 13인치 (>= 1300)
    var isMini: Bool { longEdge < 1160 }
    var isLarge13: Bool { longEdge >= 1300 }

    var outerPadding: CGFloat {
        if isCompactWidth { return 10 }
        if isLarge13 { return isPortrait ? 24 : 26 }
        if isMini { return isPortrait ? 14 : 16 }
        return isPortrait ? 18 : 22
    }

    var splitSpacing: CGFloat {
        if isCompactWidth { return 10 }
        if isLarge13 { return 22 }
        if isMini { return 14 }
        return 18
    }

    var practiceSidebarWidth: CGFloat {
        if isLarge13 { return 336 }
        if isMini { return 284 }
        return 312
    }

    var navSidebarWidth: CGFloat {
        if isLarge13 { return 292 }
        if isMini { return 248 }
        return 274
    }

    var sheetHorizontalPadding: CGFloat {
        if isCompactWidth { return 12 }
        if isLarge13 { return isPortrait ? 28 : 32 }
        if isMini { return isPortrait ? 16 : 20 }
        return isPortrait ? 22 : 26
    }

    var sheetVerticalPadding: CGFloat {
        if isCompactWidth { return 12 }
        if isLarge13 { return 24 }
        if isMini { return 15 }
        return 20
    }

    var portraitSliderWidth: CGFloat {
        if size.width >= 960 { return 150 } // 13인치 세로
        if size.width >= 810 { return 120 } // 11인치 세로
        return 88                           // mini 세로
    }

    var portraitOpacitySliderWidth: CGFloat {
        if size.width >= 960 { return 120 }
        if size.width >= 810 { return 96 }
        return 68
    }
}

// MARK: - Window Size (시트 크기 결정용)
private struct WindowSizeKey: EnvironmentKey {
    static let defaultValue: CGSize = .zero
}

extension EnvironmentValues {
    /// 앱 창의 크기. RootView가 재서 넣는다 (Split View · Slide Over · 창 크기 조절 반영).
    var windowSize: CGSize {
        get { self[WindowSizeKey.self] }
        set { self[WindowSizeKey.self] = newValue }
    }
}

/// 넓은 창에서는 시트에 최소 크기를 주고, 좁은 창(시트가 창 폭을 그대로 쓰는 경우)에서는 크기를 강제하지 않는다.
private struct SheetMinimumSize: ViewModifier {
    @Environment(\.windowSize) private var windowSize
    let width: CGFloat
    let height: CGFloat

    func body(content: Content) -> some View {
        let isWideWindow = windowSize.width >= 760 && windowSize.height >= 640
        content.frame(minWidth: isWideWindow ? width : nil, minHeight: isWideWindow ? height : nil)
    }
}

extension CGSize {
    /// 시트 안에서 쓰는 좁은 창 판정 (창 크기를 모를 때는 넓은 창으로 본다)
    var isCompactWindow: Bool { width > 0 && width < 640 }
}

extension View {
    func sheetMinimumSize(width: CGFloat, height: CGFloat) -> some View {
        modifier(SheetMinimumSize(width: width, height: height))
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

extension UIColor {
    convenience init(hex: UInt, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}

// MARK: - Reusable Card Modifier
struct PaperCardStyle: ViewModifier {
    var radius: CGFloat = Theme.radiusWidget
    var background: Color = Theme.surfacePaper
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Theme.border, lineWidth: 1)
            )
    }
}

extension View {
    func paperCard(
        radius: CGFloat = Theme.radiusWidget,
        background: Color = Theme.surfacePaper,
        padding: CGFloat = 16
    ) -> some View {
        modifier(PaperCardStyle(radius: radius, background: background, padding: padding))
    }
}
