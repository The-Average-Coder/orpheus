import Foundation

/// One idea on a song's canvas.
public struct Card: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public internal(set) var text: String
    public internal(set) var kind: CardKind
    /// True once the person has picked the kind themselves, so that editing the text doesn't guess again.
    public internal(set) var kindIsChosen: Bool
    public internal(set) var position: CanvasPoint
    public let createdAt: Date
    public internal(set) var changedAt: Date
    /// Deleted cards are kept and marked, so that a deletion can reach other devices later.
    public internal(set) var deletedAt: Date?

    init(text: String, position: CanvasPoint, now: Date) {
        id = UUID()
        self.text = text
        kind = KindGuesser.guess(text)
        kindIsChosen = false
        self.position = position
        createdAt = now
        changedAt = now
    }
}
