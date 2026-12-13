import PencilKit
import SwiftUI
import UIKit

@MainActor
final class CanvasController: ObservableObject {
    weak var canvasView: PKCanvasView?
    @Published var canUndo: Bool = false
    @Published var canRedo: Bool = false
    @Published var hasStrokes: Bool = false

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
        guard let canvasView else { return }
        canvasView.drawing = PKDrawing()
        syncState()
    }

    func loadDrawing(_ drawing: PKDrawing) {
        guard let canvasView else { return }
        canvasView.drawing = drawing
        syncState()
    }

    var currentDrawing: PKDrawing {
        canvasView?.drawing ?? PKDrawing()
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

        controller.canvasView = canvas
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
        if controller.canvasView !== uiView {
            controller.canvasView = uiView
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
            Task { @MainActor in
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
