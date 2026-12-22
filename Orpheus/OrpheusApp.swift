import SwiftUI

@main
struct OrpheusApp: App {
    @State private var library = Library()

    init() {
        Theme.registerFonts()
    }

    var body: some Scene {
        Window("Orpheus", id: "main") {
            RootView()
                .environment(library)
                .frame(minWidth: 860, minHeight: 560)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 800)
        .commands { OrpheusCommands(library: library) }
    }
}

private struct OrpheusCommands: Commands {
    let library: Library

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Song") { library.sheet = .newSong }
                .keyboardShortcut("n")
        }
        CommandGroup(replacing: .undoRedo) {
            Button("Undo") { undo() }
                .keyboardShortcut("z")
            Button("Redo") { redo() }
                .keyboardShortcut("z", modifiers: [.command, .shift])
        }
        CommandGroup(before: .toolbar) {
            Button("Zoom In") { library.zoom(by: 1.25) }
                .keyboardShortcut("+")
            Button("Zoom Out") { library.zoom(by: 0.8) }
                .keyboardShortcut("-")
            Button("Actual Size") { library.zoom = 1 }
                .keyboardShortcut("0")
            Divider()
        }
    }

    // While someone is part-way through typing, undo belongs to the text and not to the canvas.

    private func undo() {
        if let text = textBeingTyped { text.undoManager?.undo() } else { library.undo() }
    }

    private func redo() {
        if let text = textBeingTyped { text.undoManager?.redo() } else { library.redo() }
    }

    private var textBeingTyped: NSTextView? {
        guard let text = NSApp.keyWindow?.firstResponder as? NSTextView, !text.string.isEmpty else { return nil }
        return text
    }
}
