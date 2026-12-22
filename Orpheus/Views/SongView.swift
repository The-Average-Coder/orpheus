import OrpheusCore
import SwiftUI

/// One song: its name at the top, its canvas, and the typing bar.
struct SongView: View {
    let song: Song
    @Environment(Library.self) private var library
    @State private var visible = CanvasArea(x: 0, y: 0, width: 1000, height: 600)

    var body: some View {
        VStack(spacing: 0) {
            header
            Theme.line.frame(height: 1)
            CanvasView(song: song, visible: $visible)
                .overlay(alignment: .bottom) {
                    TypingBar(add: addIdea)
                        .frame(maxWidth: 620)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(song.displayTitle)
                .font(Theme.sans(30, .semibold))
            Text(song.about)
                .font(Theme.sans(17))
                .foregroundStyle(Theme.quietText)
            Spacer()
            Button("Details") { library.sheet = .details(song) }
            Button("Undo") { library.undo() }
                .disabled(!library.canUndo)
        }
        .lineLimit(1)
        .buttonStyle(PillButtonStyle(isProminent: false))
        .padding(.leading, 48)
        .padding(.trailing, 20)
        .frame(height: 80)
    }

    private func addIdea(_ text: String) {
        // The typing bar covers the bottom of the canvas, so new cards stay above it.
        let clear = CanvasArea(
            x: visible.x, y: visible.y,
            width: visible.width, height: visible.height - 116 / library.zoom
        )
        let size = CardView.typicalSize
        let position = Placement.freeSpot(
            width: size.width, height: size.height, in: clear,
            avoiding: song.cards.map {
                CanvasArea(x: $0.position.x, y: $0.position.y, width: size.width, height: size.height)
            }
        )
        library.change(song.id) { $0.addCard(text, at: position) }
    }
}

private struct TypingBar: View {
    let add: (String) -> Void
    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            TextField(
                "Type an idea", text: $text,
                prompt: Text("Type a lyric, chords, a melody, anything").foregroundStyle(Theme.quietText)
            )
            .textFieldStyle(.plain)
            .font(Theme.sans(17))
            .focused($isFocused)
            .onSubmit(submit)
            Button("Add", action: submit)
                .buttonStyle(PillButtonStyle())
        }
        .padding(.leading, 22)
        .padding(.trailing, 8)
        .frame(height: 60)
        .background(Theme.raised, in: .capsule)
        .shadow(color: .black.opacity(0.35), radius: 16, y: 6)
        .onAppear { isFocused = true }
    }

    private func submit() {
        if !text.allSatisfy(\.isWhitespace) { add(text) }
        text = ""
        isFocused = true
    }
}
