import Foundation

/// A song and everything on its canvas.
public struct Song: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    /// A rough line on what the song might be about.
    public private(set) var about: String
    public private(set) var title: String?
    /// Every card, including deleted ones, from back to front.
    public private(set) var allCards: [Card]
    public let createdAt: Date
    /// When the title or description last changed. Each card keeps its own date.
    public private(set) var detailsChangedAt: Date
    public private(set) var deletedAt: Date?

    /// Returns nil when there is no description, because every song starts from one.
    public init?(about: String, title: String = "", now: Date = .now) {
        let about = about.trimmed
        guard !about.isEmpty else { return nil }
        id = UUID()
        self.about = about
        self.title = title.trimmed.nilIfEmpty
        allCards = []
        createdAt = now
        detailsChangedAt = now
    }

    /// The cards to show, from back to front.
    public var cards: [Card] {
        allCards.filter { $0.deletedAt == nil }
    }

    public var lastChangedAt: Date {
        allCards.map(\.changedAt).reduce(detailsChangedAt, max)
    }

    // MARK: - Changing the song

    public mutating func changeDetails(about: String, title: String, now: Date = .now) {
        let about = about.trimmed.nilIfEmpty ?? self.about
        let title = title.trimmed.nilIfEmpty
        guard about != self.about || title != self.title else { return }
        self.about = about
        self.title = title
        detailsChangedAt = now
    }

    public mutating func delete(now: Date = .now) {
        deletedAt = now
        detailsChangedAt = now
    }

    // MARK: - Changing its cards

    /// Adds an idea and returns its card's id, or nil when there is nothing but space in the text.
    @discardableResult
    public mutating func addCard(_ text: String, at position: CanvasPoint, now: Date = .now) -> Card.ID? {
        let text = text.trimmed
        guard !text.isEmpty else { return nil }
        let card = Card(text: text, position: position, now: now)
        allCards.append(card)
        return card.id
    }

    /// Moves a card and brings it to the front. The canvas has no space above or left of its corner.
    public mutating func moveCard(_ id: Card.ID, to position: CanvasPoint, now: Date = .now) {
        guard let index = allCards.firstIndex(where: { $0.id == id }) else { return }
        var card = allCards.remove(at: index)
        card.position = CanvasPoint(x: max(0, position.x), y: max(0, position.y))
        card.changedAt = now
        allCards.append(card)
    }

    /// Empty text leaves the card as it was.
    public mutating func editCard(_ id: Card.ID, text: String, now: Date = .now) {
        let text = text.trimmed
        changeCard(id, now: now) { card in
            guard !text.isEmpty else { return }
            card.text = text
            if !card.kindIsChosen { card.kind = KindGuesser.guess(text) }
        }
    }

    public mutating func setKind(_ kind: CardKind, ofCard id: Card.ID, now: Date = .now) {
        changeCard(id, now: now) { card in
            card.kind = kind
            card.kindIsChosen = true
        }
    }

    public mutating func deleteCard(_ id: Card.ID, now: Date = .now) {
        changeCard(id, now: now) { $0.deletedAt = now }
    }

    private mutating func changeCard(_ id: Card.ID, now: Date, _ change: (inout Card) -> Void) {
        guard let index = allCards.firstIndex(where: { $0.id == id }) else { return }
        var card = allCards[index]
        change(&card)
        guard card != allCards[index] else { return }
        card.changedAt = now
        allCards[index] = card
    }

    // MARK: - Going back

    /// Puts the song back to how it was in `earlier`.
    ///
    /// Going back is itself a change, so whatever differs is dated now. Otherwise an older date would
    /// lose to the change being undone once songs are shared between devices.
    public func reverted(to earlier: Song, now: Date = .now) -> Song {
        var result = earlier
        if (about, title, deletedAt) != (earlier.about, earlier.title, earlier.deletedAt) {
            result.detailsChangedAt = now
        } else {
            result.detailsChangedAt = detailsChangedAt
        }

        let current = Dictionary(uniqueKeysWithValues: allCards.map { ($0.id, $0) })
        for index in result.allCards.indices where result.allCards[index] != current[result.allCards[index].id] {
            result.allCards[index].changedAt = now
        }

        let kept = Set(result.allCards.map(\.id))
        for var card in allCards where !kept.contains(card.id) {
            card.deletedAt = now
            card.changedAt = now
            result.allCards.append(card)
        }
        return result
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
