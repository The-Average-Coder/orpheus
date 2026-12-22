import OrpheusCore
import SwiftUI

/// One idea on the canvas. Drag to move it, double-click to edit it, click its kind to change it.
struct CardView: View {
    /// Roughly how much room a short idea takes, for finding space for a new one.
    static let typicalSize = CGSize(width: 240, height: 84)
    private static let maxTextWidth = 300.0

    let card: Card
    let isSelected: Bool
    @Binding var isEditing: Bool
    let zoom: Double
    let select: () -> Void
    let change: (@escaping (inout Song) -> Void) -> Void

    @State private var drag = CGSize.zero
    @State private var draft = ""
    @FocusState private var isTextFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            kindMenu
            if isEditing { editor } else { idea }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 14)
        .background(isSelected ? Theme.selected : card.kind.fill, in: .rect(cornerRadius: 16))
        .overlay {
            if card.kind == .note, !isSelected {
                RoundedRectangle(cornerRadius: 16).strokeBorder(Color(hex: 0x6B5072))
            }
        }
        .contentShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(drag == .zero ? 0 : 0.4), radius: 14, y: 8)
        .onTapGesture(count: 2) { isEditing = true }
        .simultaneousGesture(TapGesture().onEnded(select))
        .gesture(move, isEnabled: !isEditing)
        .contextMenu {
            Button("Edit") { isEditing = true }
            Menu("Kind") { kindChoices }
            Divider()
            Button("Delete", role: .destructive) { change { $0.deleteCard(card.id) } }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(card.kind.name): \(card.text)")
        .offset(x: max(0, card.position.x + drag.width), y: max(0, card.position.y + drag.height))
        .zIndex(drag == .zero ? 0 : 1)
        .onChange(of: isEditing, initial: true) { wasEditing, isEditing in
            if isEditing {
                draft = card.text
            } else if wasEditing {
                saveDraft()
            }
        }
    }

    private var idea: some View {
        WrapsAtWidth(maximum: Self.maxTextWidth) {
            Text(card.text.split(whereSeparator: \.isWhitespace).joined(separator: card.kind.wordSpacing))
                .font(card.kind.font)
                .foregroundStyle(isSelected ? Theme.onSelected : card.kind.textColor)
        }
    }

    private var editor: some View {
        TextField("Idea", text: $draft, axis: .vertical)
            .textFieldStyle(.plain)
            .font(card.kind.font)
            .foregroundStyle(isSelected ? Theme.onSelected : card.kind.textColor)
            .frame(width: Self.maxTextWidth, alignment: .leading)
            .focused($isTextFocused)
            .onAppear { isTextFocused = true }
            .onSubmit { isEditing = false }
            .onExitCommand {
                draft = card.text
                isEditing = false
            }
            .onChange(of: isTextFocused) { _, isFocused in
                if !isFocused { isEditing = false }
            }
    }

    private var kindMenu: some View {
        Menu { kindChoices } label: {
            Text(card.kind.name)
                .font(Theme.sans(13))
                .foregroundStyle(isSelected ? Theme.onSelectedQuiet : card.kind.labelColor)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Change what kind of idea this is")
    }

    private var kindChoices: some View {
        ForEach(CardKind.allCases, id: \.self) { kind in
            Button(kind.name) { change { $0.setKind(kind, ofCard: card.id) } }
        }
    }

    /// Measured against the window, because the card itself moves under the pointer.
    private var move: some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { value in
                if drag == .zero { select() }
                drag = CGSize(width: value.translation.width / zoom, height: value.translation.height / zoom)
            }
            .onEnded { _ in
                let position = CanvasPoint(x: card.position.x + drag.width, y: card.position.y + drag.height)
                drag = .zero
                change { $0.moveCard(card.id, to: position) }
            }
    }

    private func saveDraft() {
        let text = draft
        change { $0.editCard(card.id, text: text) }
    }
}

/// Hugs short text and wraps long text. A frame with a maximum width would always take the full width.
private struct WrapsAtWidth: Layout {
    let maximum: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let content = subviews.first else { return .zero }
        let natural = content.sizeThatFits(.unspecified)
        return natural.width <= maximum
            ? natural : content.sizeThatFits(ProposedViewSize(width: maximum, height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}
