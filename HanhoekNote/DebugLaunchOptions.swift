#if DEBUG
import SwiftUI

/// 디버그 빌드 전용 실행 옵션. 시뮬레이터에서 화면과 창 크기를 정해 열어 레이아웃과 스크린샷을 확인한다.
///
///     xcrun simctl launch <기기> app.geulgyeol.ios -debugWindow 375x900 -debugSection practice -debugSheet font
///
/// - `-debugWindow WxH`: 앱 화면을 이 크기(pt)의 창 안에 그린다 (좁은 창 · Split View · Slide Over 흉내)
/// - `-debugSection`: home · basics · sentences · longform · longformPractice · practice · history
/// - `-debugSheet`: custom · font
/// - `-debugSheetInline`: custom · font · about · longformPaste · longformCompleted
///   (시트 내용을 창 전체에 그린다. 좁은 창에서 시트 안 배치를 확인할 때)
/// - `-debugLanguage`: korean · english (연습 언어)
enum DebugLaunchOptions {
    private static let arguments = ProcessInfo.processInfo.arguments

    private static func value(for key: String) -> String? {
        guard let index = arguments.firstIndex(of: "-\(key)"), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    static var windowSize: CGSize? {
        guard let raw = value(for: "debugWindow") else { return nil }
        let parts = raw.lowercased().split(separator: "x").compactMap { Double($0) }
        guard parts.count == 2 else { return nil }
        return CGSize(width: parts[0], height: parts[1])
    }

    static var section: AppSection? { value(for: "debugSection").flatMap(AppSection.init(rawValue:)) }
    static var sheet: String? { value(for: "debugSheet") }
    static var inlineSheet: String? { value(for: "debugSheetInline") }
    static var language: PracticeLanguage? {
        switch value(for: "debugLanguage") {
        case "korean": return .korean
        case "english": return .english
        default: return nil
        }
    }
}

/// `-debugSheetInline`: 시트 하나를 앱 화면 대신 그린다
struct DebugSheetPreview: View {
    let kind: String
    @StateObject private var fontManager = FontManager()
    @StateObject private var store = PracticeStore()
    @StateObject private var longformStore = LongformStore()

    var body: some View {
        GeometryReader { geo in
            content.environment(\.windowSize, geo.size)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case "custom":
            CustomTextSheetView(store: store, fontManager: fontManager)
        case "font":
            FontManagerSheetView(store: store, fontManager: fontManager, previewText: store.currentItem.text)
        case "about":
            AppInfoSheetView(store: store)
        case "longformPaste":
            CustomLongformSheetView(store: store, longformStore: longformStore) { _ in }
        case "longformCompleted":
            LongformCompletedSheetView(
                work: LongformLibrary.koreanWorks[1],
                store: store,
                longformStore: longformStore,
                onReopenPage: { _ in },
                onPickNext: {}
            )
        default:
            Text(kind)
        }
    }
}

/// `-debugWindow`가 있으면 앱 화면을 그 크기의 창으로 잘라 가운데에 그린다.
struct DebugWindowFrame<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        if let size = DebugLaunchOptions.windowSize {
            ZStack {
                Color.black.opacity(0.75).ignoresSafeArea()
                content
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .overlay(Rectangle().stroke(Color.red, lineWidth: 1))
            }
        } else {
            content
        }
    }
}
#endif
