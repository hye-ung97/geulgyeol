import PencilKit
import SwiftUI
import UIKit

@MainActor
final class CanvasController: ObservableObject {
    weak var canvasView: PKCanvasView?
    @Published var canUndo: Bool = false
    @Published var canRedo: Bool = false
    @Published var hasStrokes: Bool = false

    /// 마지막 필기. 회전 · 창 크기 변경 · 화면 배치 전환으로 PKCanvasView가 새로 만들어져도
    /// 새 캔버스가 이 필기에서 이어지도록 들고 있는다.
    private(set) var drawing = PKDrawing()

    /// 새로 만든 캔버스를 연결하고, 지금까지의 필기를 옮겨 담는다.
    func attach(_ canvas: PKCanvasView) {
        canvasView = canvas
        if !drawing.strokes.isEmpty || !canvas.drawing.strokes.isEmpty {
            canvas.drawing = drawing
        }
        scheduleSync()
        #if DEBUG
        debugAttachCount += 1
        NSLog("[debug] canvas attach #\(debugAttachCount), carried strokes: \(drawing.strokes.count)")
        if DebugLaunchOptions.demoInk && debugAttachCount == 1 {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                self.loadDrawing(DebugLaunchOptions.sampleDrawing)
                NSLog("[debug] demo ink injected")
            }
        }
        #endif
    }

    #if DEBUG
    private var debugAttachCount = 0
    #endif

    /// 캔버스에서 획이 바뀔 때마다 바로(동기적으로) 기록한다.
    func recordDrawing(_ newDrawing: PKDrawing, from canvas: PKCanvasView) {
        // 화면 전환 중 잠깐 남아 있는 이전 캔버스에서 온 변경은 무시한다.
        guard canvasView == nil || canvasView === canvas else { return }
        drawing = newDrawing
    }

    private func scheduleSync() {
        Task { @MainActor in self.syncState() }
    }

    func syncState() {
        guard let canvasView else { return }
        canUndo = canvasView.undoManager?.canUndo ?? false
        canRedo = canvasView.undoManager?.canRedo ?? false
        hasStrokes = !canvasView.drawing.strokes.isEmpty
    }

    func undo() {
        canvasView?.undoManager?.undo()
        syncState()
    }

    func redo() {
        canvasView?.undoManager?.redo()
        syncState()
    }

    func clear() {
        drawing = PKDrawing()
        canvasView?.drawing = drawing
        syncState()
    }

    func loadDrawing(_ newDrawing: PKDrawing) {
        drawing = newDrawing
        canvasView?.drawing = newDrawing
        syncState()
    }

    var currentDrawing: PKDrawing {
        canvasView?.drawing ?? drawing
    }

    /// 현재 연습 캔버스(배경 용지 색 + 사용자 필기 스트로크)를 PNG 이미지로 렌더링
    func renderSnapshotImage() -> UIImage? {
        guard let canvasView else { return nil }
        let bounds = canvasView.bounds
        guard bounds.width > 10, bounds.height > 10 else { return nil }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 2.0
        let renderer = UIGraphicsImageRenderer(bounds: bounds, format: format)
        return renderer.image { ctx in
            // 크림 페이퍼 배경
            UIColor(hex: 0xFCFBF7).setFill()
            ctx.fill(bounds)

            // 은은한 기준선 가이드
            UIColor(hex: 0xE4ECE3).setStroke()
            let path = UIBezierPath()
            let spacing: CGFloat = 76
            var y: CGFloat = spacing
            while y < bounds.height - 20 {
                path.move(to: CGPoint(x: 24, y: y))
                path.addLine(to: CGPoint(x: bounds.width - 24, y: y))
                y += spacing
            }
            path.lineWidth = 1.0
            path.stroke()

            // Apple Pencil 필기 스트로크 합성
            let drawingImage = canvasView.drawing.image(from: bounds, scale: 2.0)
            drawingImage.draw(in: bounds)
        }
    }
}

/// Apple Pencil 필압·각도 및 더블탭/스퀴즈 제스처를 반영하는 투명 배경 PKCanvasView 래퍼
struct PencilCanvasView: UIViewRepresentable {
    @ObservedObject var controller: CanvasController
    var toolType: PenToolType
    var inkColor: InkColorOption
    var strokeWidth: StrokeWidthOption
    var isPencilOnly: Bool
    var onPencilAction: ((UIPencilPreferredAction) -> Void)? = nil
    var onDrawingChanged: ((PKDrawing) -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller, onPencilAction: onPencilAction, onDrawingChanged: onDrawingChanged)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.isScrollEnabled = false
        canvas.alwaysBounceVertical = false
        canvas.alwaysBounceHorizontal = false
        // 바깥 ScrollView가 손가락 스크롤을 부드럽게 처리할 수 있도록 내부 제스처 비활성화
        canvas.panGestureRecognizer.isEnabled = false
        canvas.pinchGestureRecognizer?.isEnabled = false
        canvas.drawingPolicy = isPencilOnly ? .pencilOnly : .anyInput
        canvas.tool = buildPKTool()
        canvas.delegate = context.coordinator

        // Apple Pencil 2 / Pro 더블탭(톡톡) 및 스퀴즈 제스처 인식 등록
        let pencilInteraction = UIPencilInteraction()
        pencilInteraction.delegate = context.coordinator
        canvas.addInteraction(pencilInteraction)

        // 이전 캔버스의 필기를 이어받는다 (회전 · 창 크기 변경으로 다시 만들어지는 경우)
        controller.attach(canvas)
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.onPencilAction = onPencilAction
        context.coordinator.onDrawingChanged = onDrawingChanged
        let desiredPolicy: PKCanvasViewDrawingPolicy = isPencilOnly ? .pencilOnly : .anyInput
        if uiView.drawingPolicy != desiredPolicy {
            uiView.drawingPolicy = desiredPolicy
        }
        uiView.tool = buildPKTool()
        if controller.canvasView == nil {
            controller.attach(uiView)
        }
    }

    private func buildPKTool() -> PKTool {
        let color = inkColor.uiColor
        let width = strokeWidth.pointWidth

        switch toolType {
        case .fountainPen:
            // iPadOS 17+ 만년필: Apple Pencil 필압과 각도에 따라 자연스럽게 굵기 변화
            return PKInkingTool(.fountainPen, color: color, width: width)
        case .ballpoint:
            // 굿노트 볼펜 느낌의 균일 선
            return PKInkingTool(.monoline, color: color, width: width * 0.85)
        case .pencil:
            // 연필: 펜슬 기울기 각도에 따라 음영 변화
            return PKInkingTool(.pencil, color: color, width: width * 1.15)
        case .eraser:
            return PKEraserTool(.vector)
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate, UIPencilInteractionDelegate {
        private let controller: CanvasController
        var onPencilAction: ((UIPencilPreferredAction) -> Void)?
        var onDrawingChanged: ((PKDrawing) -> Void)?

        init(
            controller: CanvasController,
            onPencilAction: ((UIPencilPreferredAction) -> Void)?,
            onDrawingChanged: ((PKDrawing) -> Void)?
        ) {
            self.controller = controller
            self.onPencilAction = onPencilAction
            self.onDrawingChanged = onDrawingChanged
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let drawing = canvasView.drawing
            // 획은 바로 기록해 둔다: 다음 순간 캔버스가 다시 만들어져도 잃지 않도록
            MainActor.assumeIsolated {
                controller.recordDrawing(drawing, from: canvasView)
            }
            Task { @MainActor in
                guard self.controller.canvasView === canvasView else { return }
                controller.syncState()
                self.onDrawingChanged?(drawing)
            }
        }

        // Apple Pencil 2 / Pro 더블탭 (iPadOS 17.5+)
        @available(iOS 17.5, *)
        func pencilInteraction(_ interaction: UIPencilInteraction, didReceiveTap tap: UIPencilInteraction.Tap) {
            dispatchPreferredAction(UIPencilInteraction.preferredTapAction)
        }

        // Apple Pencil 더블탭 하위 호환 (iPadOS 17.0 ~ 17.4)
        func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
            dispatchPreferredAction(UIPencilInteraction.preferredTapAction)
        }

        // Apple Pencil Pro 스퀴즈 지원 (iPadOS 17.5+)
        @available(iOS 17.5, *)
        func pencilInteraction(_ interaction: UIPencilInteraction, didReceiveSqueeze squeeze: UIPencilInteraction.Squeeze) {
            guard squeeze.phase == .ended else { return }
            dispatchPreferredAction(UIPencilInteraction.preferredSqueezeAction)
        }

        private func dispatchPreferredAction(_ action: UIPencilPreferredAction) {
            guard action != .ignore else { return }
            Task { @MainActor in
                self.onPencilAction?(action)
            }
        }
    }
}
