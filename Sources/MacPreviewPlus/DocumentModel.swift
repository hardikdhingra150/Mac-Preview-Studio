import AppKit
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class DocumentModel: ObservableObject {
    @Published var loadedDocument: LoadedDocument?
    @Published var loadedURL: URL?
    @Published var strokes: [Stroke] = []
    @Published var textAnnotations: [TextAnnotation] = []
    @Published var shapeAnnotations: [ShapeAnnotation] = []
    @Published var selectedTool: EditorTool = .pen
    @Published var selectedPenMode: PenMode = .draw
    @Published var selectedColor: NSColor = .systemBlue
    @Published var lineWidth: CGFloat = 5
    @Published var rotationDegrees: CGFloat = 0
    @Published var zoom: CGFloat = 1
    @Published var statusMessage = "Open a PDF/image or create a blank canvas."
    @Published var draftShape: ShapeAnnotation?
    @Published var previousDocumentTitle: String?
    @Published var recentURLs: [URL] = []

    private var undoStack: [AnnotationSnapshot] = []
    private var redoStack: [AnnotationSnapshot] = []
    private var shapeStartPoint: CGPoint?
    private var previousDocument: LoadedDocument?
    private var previousURL: URL?

    func openDocument() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.pdf, .png, .jpeg, .tiff, .gif, .bmp, .heic]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        load(url: url)
    }

    func load(url: URL) {
        clearAnnotations()
        loadedURL = url
        rememberRecent(url)
        rotationDegrees = 0
        zoom = 1

        if url.pathExtension.lowercased() == "pdf" {
            guard let pdf = PDFDocument(url: url) else {
                statusMessage = "Could not open that PDF."
                return
            }

            loadedDocument = .pdf(pdf, url)
            selectedTool = .select
            statusMessage = "PDF loaded in Select mode so scrolling works. Choose Pen to draw, sign, or underline."
            return
        }

        if let image = NSImage(contentsOf: url) {
            loadedDocument = .image(image)
            statusMessage = "Image loaded. Draw, erase, add text, rotate, or export."
        } else {
            statusMessage = "Could not open that file."
        }
    }

    func createBlankCanvas(size: CGSize = CGSize(width: 1400, height: 1000)) {
        rememberCurrentDocumentForReturn()
        clearAnnotations()
        loadedURL = nil
        rotationDegrees = 0
        zoom = 1
        loadedDocument = .blank(size)
        statusMessage = "Blank canvas created."
    }

    func returnToPreviousDocument() {
        guard let previousDocument else {
            statusMessage = "No previous document to return to."
            return
        }

        clearAnnotations()
        loadedDocument = previousDocument
        loadedURL = previousURL
        rotationDegrees = 0
        zoom = 1
        statusMessage = "Returned to \(previousDocumentTitle ?? "previous document")."
    }

    var canReturnToPreviousDocument: Bool {
        previousDocument != nil
    }

    func setSelectedColor(_ color: Color) {
        let converted = NSColor(color).usingColorSpace(.deviceRGB) ?? NSColor(color)
        selectedColor = converted
        statusMessage = "Color changed."
    }

    func clearAnnotations() {
        saveUndoState()
        strokes = []
        textAnnotations = []
        shapeAnnotations = []
        draftShape = nil
        shapeStartPoint = nil
    }

    func rotateLeft() {
        rotationDegrees -= 90
        statusMessage = "Rotated left."
    }

    func rotateRight() {
        rotationDegrees += 90
        statusMessage = "Rotated right."
    }

    func zoomIn() {
        zoom = min(zoom + 0.15, 3)
        statusMessage = "Zoom \(Int(zoom * 100))%."
    }

    func zoomOut() {
        zoom = max(zoom - 0.15, 0.35)
        statusMessage = "Zoom \(Int(zoom * 100))%."
    }

    func resetView() {
        zoom = 1
        rotationDegrees = 0
        statusMessage = "View reset."
    }

    func toggleFullScreen() {
        NSApp.keyWindow?.toggleFullScreen(nil)
    }

    func addText(at point: CGPoint) {
        saveUndoState()
        textAnnotations.append(
            TextAnnotation(
                text: "Type here",
                position: point,
                color: selectedColor,
                fontSize: 22
            )
        )
        statusMessage = "Text added. macOS spellcheck works while editing text."
    }

    func updateText(_ id: UUID, value: String) {
        guard let index = textAnnotations.firstIndex(where: { $0.id == id }) else { return }
        textAnnotations[index].text = value
    }

    func addStrokePoint(_ point: CGPoint, phase: DrawPhase) {
        switch selectedTool {
        case .pen, .highlighter:
            if phase == .began || strokes.isEmpty {
                saveUndoState()
                strokes.append(
                    Stroke(
                        points: [point],
                        color: selectedColor,
                        lineWidth: lineWidth,
                        isHighlighter: selectedTool == .highlighter
                    )
                )
            } else {
                strokes[strokes.count - 1].points.append(point)
            }
        case .eraser:
            if phase == .began {
                saveUndoState()
            }
            erase(near: point)
        case .text:
            if phase == .began {
                addText(at: point)
            }
        case .rectangle, .oval, .arrow, .redaction:
            updateShape(at: point, phase: phase)
        case .select:
            break
        }
    }

    func undo() {
        guard let snapshot = undoStack.popLast() else {
            statusMessage = "Nothing to undo."
            return
        }
        redoStack.append(currentSnapshot)
        restore(snapshot)
        statusMessage = "Undid last edit."
    }

    func redo() {
        guard let snapshot = redoStack.popLast() else {
            statusMessage = "Nothing to redo."
            return
        }
        undoStack.append(currentSnapshot)
        restore(snapshot)
        statusMessage = "Redid edit."
    }

    func erase(near point: CGPoint) {
        let threshold = max(lineWidth * 2.4, 18)
        strokes.removeAll { stroke in
            stroke.points.contains { existingPoint in
                hypot(existingPoint.x - point.x, existingPoint.y - point.y) <= threshold
            }
        }
    }

    var documentInfo: String {
        switch loadedDocument {
        case .image(let image):
            return "\(Int(image.size.width)) x \(Int(image.size.height)) image"
        case .pdf(let pdf, _):
            return "\(pdf.pageCount) page editable PDF"
        case .blank(let size):
            return "\(Int(size.width)) x \(Int(size.height)) canvas"
        case .none:
            return "No document"
        }
    }

    var documentTitle: String {
        if let loadedURL {
            return loadedURL.lastPathComponent
        }

        switch loadedDocument {
        case .blank:
            return "Untitled Canvas"
        case .none:
            return "No Document"
        case .image, .pdf:
            return "Document"
        }
    }

    var isPDFDocument: Bool {
        if case .pdf = loadedDocument {
            return true
        }
        return false
    }

    func exportPNG() {
        guard loadedDocument != nil else {
            statusMessage = "Nothing to export yet."
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "MacPreview Studio Export.png"

        guard panel.runModal() == .OK, let url = panel.url else { return }
        let image = renderSnapshot(size: CGSize(width: 1600, height: 1100))

        guard let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let png = bitmap.representation(using: .png, properties: [:]) else {
            statusMessage = "Export failed while rendering PNG."
            return
        }

        do {
            try png.write(to: url)
            statusMessage = "Exported PNG to \(url.lastPathComponent)."
        } catch {
            statusMessage = "Export failed: \(error.localizedDescription)"
        }
    }

    private func renderSnapshot(size: CGSize) -> NSImage {
        let image = NSImage(size: size)
        image.lockFocus()

        NSColor.windowBackgroundColor.setFill()
        NSRect(origin: .zero, size: size).fill()

        switch loadedDocument {
        case .image(let source):
            drawImage(source, in: NSRect(origin: .zero, size: size))
        case .blank:
            NSColor.white.setFill()
            NSRect(x: 60, y: 60, width: size.width - 120, height: size.height - 120).fill()
        case .pdf(let pdf, _):
            drawFirstPDFPage(document: pdf, in: NSRect(origin: .zero, size: size))
        case .none:
            break
        }

        for stroke in strokes {
            draw(stroke: stroke)
        }

        for shape in shapeAnnotations {
            draw(shape: shape)
        }

        for annotation in textAnnotations {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: annotation.fontSize),
                .foregroundColor: annotation.color
            ]
            annotation.text.draw(at: annotation.position, withAttributes: attributes)
        }

        image.unlockFocus()
        return image
    }

    private func drawImage(_ source: NSImage, in rect: NSRect) {
        NSGraphicsContext.current?.imageInterpolation = .high
        let sourceSize = source.size
        let scale = min(rect.width / sourceSize.width, rect.height / sourceSize.height)
        let drawSize = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
        let drawRect = NSRect(
            x: rect.midX - drawSize.width / 2,
            y: rect.midY - drawSize.height / 2,
            width: drawSize.width,
            height: drawSize.height
        )
        source.draw(in: drawRect)
    }

    func exportPDF() {
        guard case .pdf(let pdf, let sourceURL) = loadedDocument else {
            statusMessage = "Open a PDF before exporting PDF."
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.nameFieldStringValue = sourceURL.deletingPathExtension().lastPathComponent + " Edited.pdf"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        if pdf.write(to: url) {
            statusMessage = "Exported editable PDF to \(url.lastPathComponent)."
        } else {
            statusMessage = "Could not export that PDF."
        }
    }

    func pdfAnnotationDidChange(_ message: String) {
        statusMessage = message
    }

    func pdfAnnotationFinished(_ message: String) {
        selectedTool = .select
        statusMessage = "\(message) Switched back to Select so scrolling works."
    }

    private func drawFirstPDFPage(document: PDFDocument, in rect: NSRect) {
        guard let page = document.page(at: 0) else { return }

        let pageBounds = page.bounds(for: .mediaBox)
        let scale = min(rect.width / pageBounds.width, rect.height / pageBounds.height)
        let drawSize = CGSize(width: pageBounds.width * scale, height: pageBounds.height * scale)
        let drawRect = NSRect(
            x: rect.midX - drawSize.width / 2,
            y: rect.midY - drawSize.height / 2,
            width: drawSize.width,
            height: drawSize.height
        )

        NSColor.white.setFill()
        drawRect.fill()
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.saveGState()
        context.translateBy(x: drawRect.minX, y: drawRect.minY)
        context.scaleBy(x: scale, y: scale)
        page.draw(with: .mediaBox, to: context)
        context.restoreGState()
    }

    private func draw(stroke: Stroke) {
        guard stroke.points.count > 1 else { return }
        let path = NSBezierPath()
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        path.lineWidth = stroke.lineWidth
        path.move(to: stroke.points[0])
        stroke.points.dropFirst().forEach { path.line(to: $0) }
        stroke.color.withAlphaComponent(stroke.isHighlighter ? 0.35 : 1).setStroke()
        path.stroke()
    }

    private func updateShape(at point: CGPoint, phase: DrawPhase) {
        if phase == .began || draftShape == nil {
            saveUndoState()
            shapeStartPoint = point
            draftShape = ShapeAnnotation(
                kind: shapeKind(for: selectedTool),
                rect: CGRect(origin: point, size: .zero),
                color: selectedColor,
                lineWidth: lineWidth
            )
            return
        }

        guard var shape = draftShape, let start = shapeStartPoint else { return }
        shape.rect = CGRect(
            x: min(start.x, point.x),
            y: min(start.y, point.y),
            width: abs(point.x - start.x),
            height: abs(point.y - start.y)
        )

        if phase == .ended {
            shapeAnnotations.append(shape)
            draftShape = nil
            shapeStartPoint = nil
            statusMessage = "\(selectedTool.rawValue) added."
        } else {
            draftShape = shape
        }
    }

    private func shapeKind(for tool: EditorTool) -> ShapeKind {
        switch tool {
        case .rectangle: .rectangle
        case .oval: .oval
        case .arrow: .arrow
        case .redaction: .redaction
        default: .rectangle
        }
    }

    private func draw(shape: ShapeAnnotation) {
        switch shape.kind {
        case .rectangle:
            let path = NSBezierPath(rect: shape.rect)
            shape.color.setStroke()
            path.lineWidth = shape.lineWidth
            path.stroke()
        case .oval:
            let path = NSBezierPath(ovalIn: shape.rect)
            shape.color.setStroke()
            path.lineWidth = shape.lineWidth
            path.stroke()
        case .arrow:
            let path = NSBezierPath()
            path.lineCapStyle = .round
            path.lineWidth = shape.lineWidth
            path.move(to: shape.rect.origin)
            path.line(to: CGPoint(x: shape.rect.maxX, y: shape.rect.maxY))
            shape.color.setStroke()
            path.stroke()
        case .redaction:
            NSColor.black.setFill()
            shape.rect.fill()
        }
    }

    private var currentSnapshot: AnnotationSnapshot {
        AnnotationSnapshot(strokes: strokes, textAnnotations: textAnnotations, shapeAnnotations: shapeAnnotations)
    }

    private func saveUndoState() {
        undoStack.append(currentSnapshot)
        redoStack.removeAll()
        if undoStack.count > 60 {
            undoStack.removeFirst()
        }
    }

    private func restore(_ snapshot: AnnotationSnapshot) {
        strokes = snapshot.strokes
        textAnnotations = snapshot.textAnnotations
        shapeAnnotations = snapshot.shapeAnnotations
        draftShape = nil
    }

    private func rememberCurrentDocumentForReturn() {
        guard let loadedDocument else { return }
        previousDocument = loadedDocument
        previousURL = loadedURL

        if let loadedURL {
            previousDocumentTitle = loadedURL.lastPathComponent
        } else {
            previousDocumentTitle = "previous canvas"
        }
    }

    private func rememberRecent(_ url: URL) {
        recentURLs.removeAll { $0 == url }
        recentURLs.insert(url, at: 0)
        if recentURLs.count > 6 {
            recentURLs.removeLast()
        }
    }
}

enum DrawPhase {
    case began
    case changed
    case ended
}
