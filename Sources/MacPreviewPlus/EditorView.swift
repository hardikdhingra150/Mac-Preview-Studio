import AppKit
import PDFKit
import SwiftUI

struct EditorView: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        HStack(spacing: 0) {
            ToolSidebar()
            Divider().opacity(0.45)
            VStack(spacing: 0) {
                HeaderBar()
                WorkspaceView()
                StatusBar()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(AppTheme.ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ToolSidebar: View {
    @EnvironmentObject private var document: DocumentModel

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                BrandCard()

                Panel("Tools", subtitle: "Draw, write, shape, redact") {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(EditorTool.allCases) { tool in
                            ToolButton(tool: tool, isSelected: document.selectedTool == tool) {
                                document.selectedTool = tool
                            }
                        }
                    }
                }

                Panel("Style", subtitle: "Fast creative control") {
                    if document.selectedTool == .pen {
                        PenModePicker()
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(nsColor: document.selectedColor))
                                .frame(width: 42, height: 32)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(.white.opacity(0.32), lineWidth: 1)
                                )
                            ColorPicker("Custom color", selection: colorBinding, supportsOpacity: true)
                                .foregroundStyle(.white)
                        }

                        ColorSwatchGrid()
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Stroke")
                            Spacer()
                            Text("\(Int(document.lineWidth)) px")
                                .foregroundStyle(AppTheme.mint)
                                .monospacedDigit()
                        }
                        .foregroundStyle(.white.opacity(0.82))

                        Slider(value: $document.lineWidth, in: 1...40)
                            .tint(AppTheme.mint)
                    }
                }

                Panel("Actions", subtitle: document.documentInfo) {
                    ActionButton("Open", icon: "folder") { document.openDocument() }
                    ActionButton("New Canvas", icon: "doc.badge.plus") { document.createBlankCanvas() }
                    if document.canReturnToPreviousDocument {
                        ActionButton("Back to \(document.previousDocumentTitle ?? "Image")", icon: "arrowshape.turn.up.left") {
                            document.returnToPreviousDocument()
                        }
                    }
                    ActionButton("Undo", icon: "arrow.uturn.backward") { document.undo() }
                    ActionButton("Redo", icon: "arrow.uturn.forward") { document.redo() }
                    ActionButton("Clear Markup", icon: "trash") { document.clearAnnotations() }
                }

                if !document.recentURLs.isEmpty {
                    Panel("Recent", subtitle: "Jump back quickly") {
                        ForEach(document.recentURLs, id: \.self) { url in
                            ActionButton(url.lastPathComponent, icon: iconName(for: url)) {
                                document.load(url: url)
                            }
                        }
                    }
                }

                PowerCard()
            }
            .padding(18)
        }
        .frame(width: 318)
        .background(
            LinearGradient(
                colors: [AppTheme.ink, AppTheme.sidebar],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var colorBinding: Binding<Color> {
        Binding {
            Color(nsColor: document.selectedColor)
        } set: { newValue in
            document.setSelectedColor(newValue)
        }
    }

    private func iconName(for url: URL) -> String {
        url.pathExtension.lowercased() == "pdf" ? "doc.richtext" : "photo"
    }
}

private struct PenModePicker: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pen Mode")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.7))

            HStack(spacing: 8) {
                ForEach(PenMode.allCases) { mode in
                    Button {
                        document.selectedPenMode = mode
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: mode.systemImage)
                            Text(mode.rawValue)
                                .font(.caption2.weight(.bold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .foregroundStyle(document.selectedPenMode == mode ? AppTheme.ink : .white.opacity(0.78))
                        .background(document.selectedPenMode == mode ? AppTheme.mint : .white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ColorSwatchGrid: View {
    @EnvironmentObject private var document: DocumentModel

    private let swatches: [(String, Color)] = [
        ("Blue", Color(red: 0.23, green: 0.50, blue: 1.0)),
        ("Mint", AppTheme.mint),
        ("Yellow", Color(red: 1.0, green: 0.86, blue: 0.20)),
        ("Orange", Color(red: 1.0, green: 0.45, blue: 0.14)),
        ("Red", Color(red: 1.0, green: 0.18, blue: 0.22)),
        ("Pink", Color(red: 1.0, green: 0.30, blue: 0.62)),
        ("Purple", Color(red: 0.58, green: 0.36, blue: 1.0)),
        ("Black", .black)
    ]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
            ForEach(swatches, id: \.0) { name, color in
                Button {
                    document.setSelectedColor(color)
                } label: {
                    Circle()
                        .fill(color)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.45), lineWidth: 1)
                        )
                        .accessibilityLabel(name)
                }
                .buttonStyle(.plain)
                .help(name)
            }
        }
    }
}

private struct BrandCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(AppTheme.mint)
                    Image(systemName: "viewfinder.rectangular")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(AppTheme.ink)
                }
                .frame(width: 58, height: 58)

                VStack(alignment: .leading, spacing: 2) {
                    Text("MacPreview Studio")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("PDF and image studio")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(AppTheme.mint)
                }
            }

            Text("A sharp Mac studio for editing PDFs, painting over images, redacting, writing with spellcheck, shaping, rotating, zooming, and exporting.")
                .font(.callout)
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(AppTheme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(.white.opacity(0.12))
        )
    }
}

private struct Panel<Content: View>: View {
    var title: String
    var subtitle: String
    @ViewBuilder var content: Content

    init(_ title: String, subtitle: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
            content
        }
        .padding(16)
        .background(.white.opacity(0.075))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(.white.opacity(0.09))
        )
    }
}

private struct ToolButton: View {
    let tool: EditorTool
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: tool.systemImage)
                    .font(.system(size: 19, weight: .bold))
                Text(tool.rawValue)
                    .font(.caption.weight(.bold))
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .foregroundStyle(isSelected ? AppTheme.ink : .white.opacity(0.82))
            .background(isSelected ? AppTheme.mint : .white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? .white.opacity(0.35) : .white.opacity(0.08))
            )
        }
        .buttonStyle(.plain)
    }
}

private struct ActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    init(_ title: String, icon: String, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 22)
                Text(title)
                Spacer()
            }
            .font(.callout.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

private struct PowerCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("More powerful than Preview")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            Label("Editable PDF annotations you can export", systemImage: "pencil.and.scribble")
            Label("Redaction blocks for hiding sensitive areas", systemImage: "eye.slash")
            Label("Highlighter + freehand paint layer", systemImage: "paintbrush.pointed")
            Label("Spellchecked text boxes", systemImage: "checkmark.bubble")
            Label("Shapes and arrows for tutorials", systemImage: "arrow.up.right")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.white.opacity(0.72))
        .padding(16)
        .background(AppTheme.gold.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

private struct HeaderBar: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(document.documentTitle)
                    .font(.title2.weight(.black))
                    .foregroundStyle(.white)
                Text(document.documentInfo)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.58))
            }

            Spacer()

            HeaderButton("Zoom Out", icon: "minus.magnifyingglass") { document.zoomOut() }
            Text("\(Int(document.zoom * 100))%")
                .font(.callout.monospacedDigit().weight(.bold))
                .foregroundStyle(AppTheme.mint)
                .frame(width: 58)
            HeaderButton("Zoom In", icon: "plus.magnifyingglass") { document.zoomIn() }
            HeaderButton("Reset", icon: "arrow.counterclockwise") { document.resetView() }
            HeaderButton("Left", icon: "rotate.left") { document.rotateLeft() }
            HeaderButton("Right", icon: "rotate.right") { document.rotateRight() }
            HeaderButton("Full Screen", icon: "arrow.up.left.and.arrow.down.right") { document.toggleFullScreen() }

            if document.isPDFDocument {
                Button {
                    document.exportPDF()
                } label: {
                    Label("Export PDF", systemImage: "doc.badge.arrow.up")
                        .font(.callout.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(AppTheme.plum)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            Button {
                document.exportPNG()
            } label: {
                Label("Export PNG", systemImage: "square.and.arrow.up")
                    .font(.callout.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
            }
            .buttonStyle(.plain)
            .foregroundStyle(AppTheme.ink)
            .background(AppTheme.mint)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .background(AppTheme.ink.opacity(0.96))
        .frame(maxWidth: .infinity)
    }
}

private struct HeaderButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    init(_ title: String, icon: String, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .frame(width: 34, height: 34)
                .contentShape(Rectangle())
        }
        .help(title)
        .buttonStyle(.plain)
        .foregroundStyle(.white.opacity(0.84))
        .background(.white.opacity(0.09))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct WorkspaceView: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppTheme.canvasBackground

                Circle()
                    .fill(AppTheme.mint.opacity(0.2))
                    .frame(width: 360, height: 360)
                    .blur(radius: 80)
                    .offset(x: -geometry.size.width * 0.22, y: -geometry.size.height * 0.2)

                Circle()
                    .fill(AppTheme.gold.opacity(0.17))
                    .frame(width: 420, height: 420)
                    .blur(radius: 90)
                    .offset(x: geometry.size.width * 0.22, y: geometry.size.height * 0.22)

                if let loadedDocument = document.loadedDocument {
                    DocumentStage(loadedDocument: loadedDocument, availableSize: geometry.size)
                } else {
                    EmptyWorkspace()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}

private struct DocumentStage: View {
    @EnvironmentObject private var document: DocumentModel
    let loadedDocument: LoadedDocument
    let availableSize: CGSize

    var body: some View {
        switch loadedDocument {
        case .pdf(let pdf, let url):
            PDFReaderStage(pdf: pdf, url: url)
                .padding(26)
                .frame(width: availableSize.width, height: availableSize.height)
        case .image, .blank:
            ScrollView([.horizontal, .vertical]) {
                ZStack {
                    DocumentContentView(loadedDocument: loadedDocument)
                        .rotationEffect(.degrees(document.rotationDegrees))
                    AnnotationLayer()
                }
                .frame(
                    width: max(availableSize.width - 120, 980),
                    height: max(availableSize.height - 120, 700)
                )
                .scaleEffect(document.zoom)
                .padding(60)
                .frame(
                    minWidth: availableSize.width,
                    minHeight: availableSize.height,
                    alignment: .center
                )
            }
        }
    }
}

private struct PDFReaderStage: View {
    @EnvironmentObject private var document: DocumentModel
    let pdf: PDFDocument
    let url: URL

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label("Editable PDF Mode", systemImage: "pencil.and.scribble")
                    .font(.headline.weight(.bold))
                Spacer()
                Text("Select scrolls normally. Pen has Draw, Sign, and Underline modes.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .foregroundStyle(.white)
            .background(.white.opacity(0.08))

            PDFKitView(pdf: pdf)
                .background(.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.38), radius: 30, y: 18)
    }
}

private struct EmptyWorkspace: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "doc.viewfinder")
                .font(.system(size: 76, weight: .thin))
                .foregroundStyle(AppTheme.mint)
            Text("Open your first file")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("MacPreview Studio keeps PDFs editable and gives images/canvases a creative markup layer.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.62))
            HStack {
                Button("Open File") { document.openDocument() }
                Button("New Canvas") { document.createBlankCanvas() }
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.mint)
        }
        .padding(44)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 32))
    }
}

private struct DocumentContentView: View {
    let loadedDocument: LoadedDocument

    var body: some View {
        switch loadedDocument {
        case .image(let image):
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .padding(18)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: .black.opacity(0.38), radius: 28, y: 20)
        case .pdf(let pdf, _):
            PDFKitView(pdf: pdf)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: .black.opacity(0.38), radius: 28, y: 20)
        case .blank:
            RoundedRectangle(cornerRadius: 18)
                .fill(.white)
                .overlay(alignment: .topLeading) {
                    Text("Blank Canvas")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.black.opacity(0.35))
                        .padding(18)
                }
                .shadow(color: .black.opacity(0.38), radius: 28, y: 20)
        }
    }
}

private struct AnnotationLayer: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    drawStrokes(context: context)
                    drawShapes(context: context)
                }

                ForEach(document.textAnnotations) { annotation in
                    SpellcheckedTextEditor(
                        text: textBinding(for: annotation.id),
                        color: annotation.color,
                        fontSize: annotation.fontSize
                    )
                    .frame(width: 240, height: 84)
                    .position(annotation.position)
                }

                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .gesture(drawGesture(in: proxy.size))
            }
        }
    }

    private func drawStrokes(context: GraphicsContext) {
        for stroke in document.strokes {
            guard let first = stroke.points.first else { continue }
            var path = Path()
            path.move(to: first)
            for point in stroke.points.dropFirst() {
                path.addLine(to: point)
            }
            context.stroke(
                path,
                with: .color(Color(nsColor: stroke.color).opacity(stroke.isHighlighter ? 0.35 : 1)),
                style: StrokeStyle(lineWidth: stroke.lineWidth, lineCap: .round, lineJoin: .round)
            )
        }
    }

    private func drawShapes(context: GraphicsContext) {
        for shape in document.shapeAnnotations + [document.draftShape].compactMap({ $0 }) {
            let rect = shape.rect
            switch shape.kind {
            case .rectangle:
                context.stroke(
                    Path(roundedRect: rect, cornerRadius: 8),
                    with: .color(Color(nsColor: shape.color)),
                    style: StrokeStyle(lineWidth: shape.lineWidth, lineCap: .round, lineJoin: .round)
                )
            case .oval:
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(Color(nsColor: shape.color)),
                    style: StrokeStyle(lineWidth: shape.lineWidth, lineCap: .round, lineJoin: .round)
                )
            case .arrow:
                drawArrow(shape, context: context)
            case .redaction:
                context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(.black))
            }
        }
    }

    private func drawArrow(_ shape: ShapeAnnotation, context: GraphicsContext) {
        let start = shape.rect.origin
        let end = CGPoint(x: shape.rect.maxX, y: shape.rect.maxY)
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        context.stroke(
            path,
            with: .color(Color(nsColor: shape.color)),
            style: StrokeStyle(lineWidth: shape.lineWidth, lineCap: .round, lineJoin: .round)
        )

        let angle = atan2(end.y - start.y, end.x - start.x)
        let headLength: CGFloat = max(16, shape.lineWidth * 3)
        var head = Path()
        head.move(to: end)
        head.addLine(to: CGPoint(x: end.x - headLength * cos(angle - .pi / 6), y: end.y - headLength * sin(angle - .pi / 6)))
        head.move(to: end)
        head.addLine(to: CGPoint(x: end.x - headLength * cos(angle + .pi / 6), y: end.y - headLength * sin(angle + .pi / 6)))
        context.stroke(
            head,
            with: .color(Color(nsColor: shape.color)),
            style: StrokeStyle(lineWidth: shape.lineWidth, lineCap: .round, lineJoin: .round)
        )
    }

    private func drawGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let phase: DrawPhase = value.translation == .zero ? .began : .changed
                document.addStrokePoint(value.location.clamped(to: size), phase: phase)
            }
            .onEnded { value in
                document.addStrokePoint(value.location.clamped(to: size), phase: .ended)
            }
    }

    private func textBinding(for id: UUID) -> Binding<String> {
        Binding {
            document.textAnnotations.first(where: { $0.id == id })?.text ?? ""
        } set: { value in
            document.updateText(id, value: value)
        }
    }
}

private struct StatusBar: View {
    @EnvironmentObject private var document: DocumentModel

    var body: some View {
        HStack(spacing: 16) {
            Label(document.statusMessage, systemImage: "sparkle.magnifyingglass")
            Spacer()
            Label(document.selectedTool.rawValue, systemImage: document.selectedTool.systemImage)
            Label("\(document.strokes.count + document.shapeAnnotations.count + document.textAnnotations.count) items", systemImage: "square.stack.3d.up")
        }
        .font(.callout.weight(.semibold))
        .foregroundStyle(.white.opacity(0.68))
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(AppTheme.ink)
        .frame(maxWidth: .infinity)
    }
}

private struct PDFKitView: NSViewRepresentable {
    @EnvironmentObject private var documentModel: DocumentModel
    let pdf: PDFDocument

    func makeCoordinator() -> Coordinator {
        Coordinator(documentModel: documentModel)
    }

    func makeNSView(context: Context) -> PDFView {
        let view = EditablePDFView()
        view.editingCoordinator = context.coordinator
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.displaysPageBreaks = true
        view.pageBreakMargins = NSEdgeInsets(top: 14, left: 0, bottom: 14, right: 0)
        view.backgroundColor = .clear
        view.minScaleFactor = 0.25
        view.maxScaleFactor = 5
        view.document = pdf
        view.enclosingScrollView?.hasVerticalScroller = true
        view.enclosingScrollView?.hasHorizontalScroller = true
        return view
    }

    func updateNSView(_ view: PDFView, context: Context) {
        if view.document !== pdf {
            view.document = pdf
        }
        view.autoScales = true
        if let editable = view as? EditablePDFView {
            editable.editingCoordinator = context.coordinator
        }
    }

    @MainActor
    final class Coordinator {
        private let documentModel: DocumentModel
        private var startPoint: CGPoint?
        private var currentPage: PDFPage?
        private var sampledPoints: [CGPoint] = []

        init(documentModel: DocumentModel) {
            self.documentModel = documentModel
        }

        var selectedTool: EditorTool {
            documentModel.selectedTool
        }

        func begin(at viewPoint: CGPoint, in view: PDFView) -> Bool {
            guard selectedTool != .select else { return false }
            guard let page = editablePage(at: viewPoint, in: view) else { return false }

            let pagePoint = view.convert(viewPoint, to: page)
            startPoint = pagePoint
            currentPage = page
            sampledPoints = [pagePoint]

            if selectedTool == .text {
                addFreeText(to: page, at: pagePoint)
                return true
            }

            if selectedTool == .eraser {
                eraseAnnotation(on: page, at: pagePoint)
                return true
            }

            return true
        }

        func drag(to viewPoint: CGPoint, in view: PDFView) {
            guard selectedTool != .select,
                  let page = currentPage ?? editablePage(at: viewPoint, in: view) else { return }
            sampledPoints.append(view.convert(viewPoint, to: page))
        }

        func end(at viewPoint: CGPoint, in view: PDFView) {
            guard selectedTool != .select,
                  selectedTool != .text,
                  selectedTool != .eraser,
                  let page = currentPage ?? editablePage(at: viewPoint, in: view),
                  let startPoint else {
                reset()
                return
            }

            let endPoint = view.convert(viewPoint, to: page)

            switch selectedTool {
            case .pen:
                switch documentModel.selectedPenMode {
                case .draw, .signature:
                    addInk(to: page)
                case .underline:
                    addUnderline(to: page, from: startPoint, to: endPoint)
                }
            case .highlighter:
                addInk(to: page)
            case .rectangle, .oval, .redaction:
                addShape(to: page, rect: normalizedRect(from: startPoint, to: endPoint))
            case .arrow:
                addArrow(to: page, from: startPoint, to: endPoint)
            case .select, .eraser, .text:
                break
            }

            reset()
        }

        private func addInk(to page: PDFPage) {
            guard sampledPoints.count > 1 else { return }
            let pageBounds = page.bounds(for: .mediaBox)
            let path = NSBezierPath()
            path.move(to: sampledPoints[0])
            sampledPoints.dropFirst().forEach { path.line(to: $0) }
            path.lineCapStyle = .round
            path.lineJoinStyle = .round

            let annotation = PDFAnnotation(bounds: pageBounds, forType: .ink, withProperties: nil)
            annotation.add(path)
            annotation.color = documentModel.selectedColor.withAlphaComponent(selectedTool == .highlighter ? 0.35 : 1)
            annotation.border = PDFBorder()
            annotation.border?.lineWidth = documentModel.selectedPenMode == .signature ? max(documentModel.lineWidth, 4) : documentModel.lineWidth
            page.addAnnotation(annotation)
            let message = switch selectedTool {
            case .highlighter: "Highlight added to PDF."
            case .pen where documentModel.selectedPenMode == .signature: "Signature added to PDF."
            default: "Pen stroke added to PDF."
            }
            documentModel.pdfAnnotationFinished(message)
        }

        private func addFreeText(to page: PDFPage, at point: CGPoint) {
            guard let text = requestPDFText(), !text.isEmpty else {
                documentModel.pdfAnnotationDidChange("Text annotation cancelled.")
                return
            }

            let width = max(220, min(520, CGFloat(text.count) * 9))
            let annotation = PDFAnnotation(
                bounds: CGRect(x: point.x, y: point.y, width: width, height: 72),
                forType: .freeText,
                withProperties: nil
            )
            annotation.contents = text
            annotation.font = .systemFont(ofSize: 18, weight: .semibold)
            annotation.fontColor = documentModel.selectedColor
            annotation.color = .clear
            page.addAnnotation(annotation)
            documentModel.pdfAnnotationFinished("Text added to PDF.")
        }

        private func requestPDFText() -> String? {
            let alert = NSAlert()
            alert.messageText = "Add text to PDF"
            alert.informativeText = "Type the text you want to place on this PDF page."
            alert.addButton(withTitle: "Add Text")
            alert.addButton(withTitle: "Cancel")

            let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 360, height: 96))
            textView.string = ""
            textView.font = .systemFont(ofSize: 16)
            textView.isContinuousSpellCheckingEnabled = true
            textView.isGrammarCheckingEnabled = true
            textView.isAutomaticSpellingCorrectionEnabled = true

            let scrollView = NSScrollView(frame: textView.frame)
            scrollView.hasVerticalScroller = true
            scrollView.borderType = .bezelBorder
            scrollView.documentView = textView
            alert.accessoryView = scrollView

            let response = alert.runModal()
            return response == .alertFirstButtonReturn ? textView.string.trimmingCharacters(in: .whitespacesAndNewlines) : nil
        }

        private func addShape(to page: PDFPage, rect: CGRect) {
            guard rect.width > 4, rect.height > 4 else { return }
            let annotationType: PDFAnnotationSubtype = switch selectedTool {
            case .oval: .circle
            case .redaction: .square
            default: .square
            }

            let annotation = PDFAnnotation(bounds: rect, forType: annotationType, withProperties: nil)
            annotation.color = selectedTool == .redaction ? .black : documentModel.selectedColor
            annotation.interiorColor = selectedTool == .redaction ? .black : .clear
            annotation.border = PDFBorder()
            annotation.border?.lineWidth = selectedTool == .redaction ? 0 : documentModel.lineWidth
            page.addAnnotation(annotation)
            documentModel.pdfAnnotationFinished(selectedTool == .redaction ? "Redaction block added to PDF." : "Shape added to PDF.")
        }

        private func addArrow(to page: PDFPage, from start: CGPoint, to end: CGPoint) {
            let bounds = normalizedRect(from: start, to: end).insetBy(dx: -24, dy: -24)
            let annotation = PDFAnnotation(bounds: bounds, forType: .line, withProperties: nil)
            annotation.startPoint = start
            annotation.endPoint = end
            annotation.endLineStyle = .closedArrow
            annotation.color = documentModel.selectedColor
            annotation.border = PDFBorder()
            annotation.border?.lineWidth = documentModel.lineWidth
            page.addAnnotation(annotation)
            documentModel.pdfAnnotationFinished("Arrow added to PDF.")
        }

        private func addUnderline(to page: PDFPage, from start: CGPoint, to end: CGPoint) {
            let y = min(start.y, end.y)
            let left = min(start.x, end.x)
            let right = max(start.x, end.x)
            guard abs(right - left) > 8 else { return }

            let startPoint = CGPoint(x: left, y: y)
            let endPoint = CGPoint(x: right, y: y)
            let bounds = page.bounds(for: .mediaBox)
            let annotation = PDFAnnotation(bounds: bounds, forType: .line, withProperties: nil)
            annotation.startPoint = startPoint
            annotation.endPoint = endPoint
            annotation.color = documentModel.selectedColor
            annotation.border = PDFBorder()
            annotation.border?.lineWidth = max(documentModel.lineWidth, 2)
            page.addAnnotation(annotation)
            documentModel.pdfAnnotationFinished("Underline added to PDF.")
        }

        private func eraseAnnotation(on page: PDFPage, at point: CGPoint) {
            guard let annotation = page.annotations.last(where: { $0.bounds.insetBy(dx: -8, dy: -8).contains(point) }) else {
                documentModel.pdfAnnotationDidChange("No PDF annotation found there.")
                return
            }
            page.removeAnnotation(annotation)
            documentModel.pdfAnnotationFinished("PDF annotation erased.")
        }

        private func boundsFor(points: [CGPoint]) -> CGRect {
            let xs = points.map(\.x)
            let ys = points.map(\.y)
            return CGRect(
                x: xs.min() ?? 0,
                y: ys.min() ?? 0,
                width: (xs.max() ?? 0) - (xs.min() ?? 0),
                height: (ys.max() ?? 0) - (ys.min() ?? 0)
            )
        }

        private func normalizedRect(from start: CGPoint, to end: CGPoint) -> CGRect {
            CGRect(
                x: min(start.x, end.x),
                y: min(start.y, end.y),
                width: abs(end.x - start.x),
                height: abs(end.y - start.y)
            )
        }

        private func reset() {
            startPoint = nil
            currentPage = nil
            sampledPoints = []
        }

        private func editablePage(at viewPoint: CGPoint, in view: PDFView) -> PDFPage? {
            guard let page = view.page(for: viewPoint, nearest: false) else { return nil }
            let pagePoint = view.convert(viewPoint, to: page)
            guard page.bounds(for: .mediaBox).contains(pagePoint) else { return nil }
            return page
        }
    }
}

@MainActor
private final class EditablePDFView: PDFView {
    var editingCoordinator: PDFKitView.Coordinator?

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if editingCoordinator?.begin(at: point, in: self) == true {
            return
        }
        super.mouseDown(with: event)
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if shouldCapturePDFEditingEvents {
            editingCoordinator?.drag(to: point, in: self)
            return
        }
        super.mouseDragged(with: event)
    }

    override func mouseUp(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if shouldCapturePDFEditingEvents {
            editingCoordinator?.end(at: point, in: self)
            return
        }
        super.mouseUp(with: event)
    }

    override func scrollWheel(with event: NSEvent) {
        super.scrollWheel(with: event)
    }

    private var shouldCapturePDFEditingEvents: Bool {
        guard let tool = editingCoordinator?.selectedTool else { return false }
        return tool != .select
    }
}

private struct SpellcheckedTextEditor: NSViewRepresentable {
    @Binding var text: String
    var color: NSColor
    var fontSize: CGFloat

    func makeNSView(context: Context) -> NSTextView {
        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.string = text
        textView.drawsBackground = true
        textView.backgroundColor = NSColor.textBackgroundColor.withAlphaComponent(0.82)
        textView.textColor = color
        textView.font = .systemFont(ofSize: fontSize, weight: .semibold)
        textView.isContinuousSpellCheckingEnabled = true
        textView.isGrammarCheckingEnabled = true
        textView.isAutomaticSpellingCorrectionEnabled = true
        textView.textContainerInset = NSSize(width: 10, height: 8)
        textView.wantsLayer = true
        textView.layer?.cornerRadius = 10
        return textView
    }

    func updateNSView(_ textView: NSTextView, context: Context) {
        if textView.string != text {
            textView.string = text
        }
        textView.textColor = color
        textView.font = .systemFont(ofSize: fontSize, weight: .semibold)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        @Binding private var text: String

        init(text: Binding<String>) {
            _text = text
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text = textView.string
        }
    }
}

private enum AppTheme {
    static let ink = Color(red: 0.035, green: 0.048, blue: 0.075)
    static let sidebar = Color(red: 0.075, green: 0.095, blue: 0.14)
    static let mint = Color(red: 0.52, green: 0.98, blue: 0.78)
    static let gold = Color(red: 1, green: 0.72, blue: 0.28)
    static let plum = Color(red: 0.48, green: 0.28, blue: 0.92)

    static let cardGradient = LinearGradient(
        colors: [
            Color(red: 0.12, green: 0.18, blue: 0.24),
            Color(red: 0.04, green: 0.08, blue: 0.12)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let canvasBackground = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.075, blue: 0.105),
            Color(red: 0.11, green: 0.13, blue: 0.17),
            Color(red: 0.035, green: 0.045, blue: 0.07)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

private extension CGPoint {
    func clamped(to size: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(x, 0), size.width),
            y: min(max(y, 0), size.height)
        )
    }
}
