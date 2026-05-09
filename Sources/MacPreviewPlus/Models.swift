import AppKit
import PDFKit
import SwiftUI

enum EditorTool: String, CaseIterable, Identifiable {
    case select = "Select"
    case pen = "Pen"
    case highlighter = "Highlight"
    case eraser = "Eraser"
    case text = "Text"
    case rectangle = "Box"
    case oval = "Oval"
    case arrow = "Arrow"
    case redaction = "Redact"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .select: "cursorarrow"
        case .pen: "pencil.tip"
        case .highlighter: "highlighter"
        case .eraser: "eraser"
        case .text: "textformat"
        case .rectangle: "rectangle"
        case .oval: "oval"
        case .arrow: "arrow.up.right"
        case .redaction: "eye.slash"
        }
    }
}

enum PenMode: String, CaseIterable, Identifiable {
    case draw = "Draw"
    case signature = "Sign"
    case underline = "Underline"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .draw: "pencil.tip"
        case .signature: "signature"
        case .underline: "underline"
        }
    }
}

struct Stroke: Identifiable {
    let id = UUID()
    var points: [CGPoint]
    var color: NSColor
    var lineWidth: CGFloat
    var isHighlighter: Bool
}

struct TextAnnotation: Identifiable {
    let id = UUID()
    var text: String
    var position: CGPoint
    var color: NSColor
    var fontSize: CGFloat
}

enum ShapeKind {
    case rectangle
    case oval
    case arrow
    case redaction
}

struct ShapeAnnotation: Identifiable {
    let id = UUID()
    var kind: ShapeKind
    var rect: CGRect
    var color: NSColor
    var lineWidth: CGFloat
}

struct AnnotationSnapshot {
    var strokes: [Stroke]
    var textAnnotations: [TextAnnotation]
    var shapeAnnotations: [ShapeAnnotation]
}

enum LoadedDocument {
    case image(NSImage)
    case pdf(PDFDocument, URL)
    case blank(CGSize)
}
