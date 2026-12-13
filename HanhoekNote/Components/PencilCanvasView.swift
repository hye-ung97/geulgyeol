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

/// Apple Pencil 필압·각도를 반영하는 투명 배경 PKCanvasView 래퍼
struct PencilCanvasView: UIViewRepresentable {
    @ObservedObject var controller: CanvasController
    var toolType: PenToolType
    var inkColor: InkColorOption
    var strokeWidth: StrokeWidthOption
    var isPencilOnly: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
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
        controller.canvasView = canvas
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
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
            return PKInkingTool(.pencil, color: color, width: width * 1.1)
        case .eraser:
            return PKEraserTool(.vector)
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        private let controller: CanvasController

        init(controller: CanvasController) {
            self.controller = controller
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            Task { @MainActor in
                controller.syncState()
            }
        }
    }
}
