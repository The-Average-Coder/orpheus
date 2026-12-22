import OrpheusCore
import SwiftUI

/// The space a song's cards sit on. It scrolls, zooms, and grows as cards are moved outwards.
struct CanvasView: View {
    let song: Song
    /// The part of the canvas on screen, in the canvas's own measurements.
    @Binding var visible: CanvasArea

    @Environment(Library.self) private var library
    @State private var selection: Card.ID?
    @State private var editing: Card.ID?
    @State private var zoomAtPinchStart: Double?
    @FocusState private var isFocused: Bool

    var body: some View {
        GeometryReader { window in
            let zoom = library.zoom
            let size = canvasSize(filling: window.size)
            ScrollView([.horizontal, .vertical]) {
                cards
                    .frame(width: size.width, height: size.height, alignment: .topLeading)
                    .background { background }
                    .scaleEffect(zoom, anchor: .topLeading)
                    .frame(width: size.width * zoom, height: size.height * zoom, alignment: .topLeading)
            }
            .defaultScrollAnchor(.topLeading)
            .onScrollGeometryChange(for: CGRect.self) { $0.visibleRect } action: { _, rect in
                visible = CanvasArea(
                    x: max(0, rect.minX / zoom), y: max(0, rect.minY / zoom),
                    width: rect.width / zoom, height: rect.height / zoom
                )
            }
            .simultaneousGesture(pinch)
        }
        .overlay { if song.cards.isEmpty { hint } }
        .focusable()
        .focusEffectDisabled()
        .focused($isFocused)
        .onDeleteCommand(perform: deleteSelection)
        .onExitCommand { selection = nil }
    }

    private var cards: some View {
        ZStack(alignment: .topLeading) {
            ForEach(song.cards) { card in
                CardView(
                    card: card,
                    isSelected: card.id == selection,
                    isEditing: Binding { editing == card.id } set: { editing = $0 ? card.id : nil },
                    zoom: library.zoom,
                    select: { select(card.id) },
                    change: { change in library.change(song.id) { change(&$0) } }
                )
            }
        }
    }

    private var background: some View {
        Theme.canvas
            .contentShape(.rect)
            .onTapGesture {
                selection = nil
                editing = nil
                isFocused = true
            }
    }

    private var hint: some View {
        VStack(spacing: 12) {
            Text("Put anything down.")
                .font(Theme.serif(30))
            Text("A line, some chords, a melody or half a thought. You can sort it out later.")
                .font(Theme.sans(16))
                .foregroundStyle(Theme.quietText)
        }
        .padding(.bottom, 80)
        .allowsHitTesting(false)
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = zoomAtPinchStart ?? library.zoom
                zoomAtPinchStart = start
                library.zoom = (start * value.magnification).clamped(to: Library.zoomRange)
            }
            .onEnded { _ in zoomAtPinchStart = nil }
    }

    /// Always at least fills the window, with space to spare beyond the furthest card.
    private func canvasSize(filling window: CGSize) -> CGSize {
        let margin = 600.0
        let right = song.cards.map(\.position.x).max() ?? 0
        let bottom = song.cards.map(\.position.y).max() ?? 0
        return CGSize(
            width: max(window.width / library.zoom, right + margin),
            height: max(window.height / library.zoom, bottom + margin)
        )
    }

    private func select(_ id: Card.ID) {
        selection = id
        if editing != id {
            editing = nil
            isFocused = true
        }
    }

    private func deleteSelection() {
        guard let selection, editing == nil else { return }
        library.change(song.id) { $0.deleteCard(selection) }
        self.selection = nil
    }
}
