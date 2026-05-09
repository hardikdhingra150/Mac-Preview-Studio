import SwiftUI

@main
struct MacPreviewPlusApp: App {
    @StateObject private var document = DocumentModel()

    var body: some Scene {
        WindowGroup {
            EditorView()
                .environmentObject(document)
                .frame(minWidth: 1280, minHeight: 820)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1500, height: 950)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Blank Canvas") {
                    document.createBlankCanvas()
                }
                .keyboardShortcut("n", modifiers: [.command])

                Button("Open...") {
                    document.openDocument()
                }
                .keyboardShortcut("o", modifiers: [.command])
            }

            CommandGroup(after: .saveItem) {
                Button("Export PNG...") {
                    document.exportPNG()
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])

                Button("Export Edited PDF...") {
                    document.exportPDF()
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])
            }

            CommandGroup(replacing: .undoRedo) {
                Button("Undo") {
                    document.undo()
                }
                .keyboardShortcut("z", modifiers: [.command])

                Button("Redo") {
                    document.redo()
                }
                .keyboardShortcut("z", modifiers: [.command, .shift])
            }

            CommandMenu("View") {
                Button("Toggle Full Screen") {
                    document.toggleFullScreen()
                }
                .keyboardShortcut("f", modifiers: [.command, .control])

                Button("Zoom In") {
                    document.zoomIn()
                }
                .keyboardShortcut("+", modifiers: [.command])

                Button("Zoom Out") {
                    document.zoomOut()
                }
                .keyboardShortcut("-", modifiers: [.command])

                Button("Reset View") {
                    document.resetView()
                }
                .keyboardShortcut("0", modifiers: [.command])
            }
        }
    }
}
