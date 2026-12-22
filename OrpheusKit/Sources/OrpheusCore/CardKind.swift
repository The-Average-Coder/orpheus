/// What sort of idea a card holds.
public enum CardKind: String, Codable, CaseIterable, Sendable {
    case lyric
    case chords
    case melody
    case instrument
    case note
}
