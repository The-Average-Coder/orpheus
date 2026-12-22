import Foundation

/// Guesses what kind of idea someone has typed, so they never have to say.
///
/// The guess only has to be right most of the time: the person can change it on the card.
public enum KindGuesser {
    public static func guess(_ text: String) -> CardKind {
        let symbols = musicalSymbols(in: text)
        if !symbols.isEmpty {
            if isMelody(symbols) { return .melody }
            if symbols.allSatisfy(isChord) { return .chords }
        }
        if looksLikeNote(text) { return .note }
        if looksLikeInstrument(text) { return .instrument }
        return .lyric
    }

    /// Splits on spaces and on the separators people put between chords, such as "Am | F - C, G".
    private static func musicalSymbols(in text: String) -> [String] {
        text.split { $0.isWhitespace || "|,-–—".contains($0) }.map(String.init)
    }

    private static func isChord(_ symbol: String) -> Bool {
        let chord = #/
            [A-G][\#b♯♭]?
            (?:maj|min|dim|aug|sus|add|m|M|\+|°|ø)?
            \d{0,2}
            (?:(?:maj|sus|add|no|b|\#|♭|♯)\d{1,2})*
            (?:/[A-G][\#b♯♭]?)?
        /#
        return symbol.wholeMatch(of: chord) != nil
    }

    /// Plain capitals such as "A C G" could be chords or a melody and are left as chords.
    /// Lower-case letters, or notes with an octave such as "E4 G4", can only be a melody.
    private static func isMelody(_ symbols: [String]) -> Bool {
        if symbols.count >= 3, symbols.allSatisfy({ $0.wholeMatch(of: #/[a-g][#b♯♭]?/#) != nil }) {
            return true
        }
        let octaves = symbols.compactMap { $0.wholeMatch(of: #/[A-Ga-g][#b♯♭]?([0-8])/#)?.output.1 }
        // "C5 D5 G5" are power chords and "G6 A7" are chords, so another octave has to appear too.
        return octaves.count == symbols.count && octaves.contains { !["5", "6", "7"].contains($0) }
    }

    private static func looksLikeNote(_ text: String) -> Bool {
        let openings = ["title:", "note:", "idea:", "mood:", "feels like", "sounds like", "reference:"]
        let lowercased = text.lowercased()
        return openings.contains { lowercased.hasPrefix($0) }
    }

    /// Only short phrases count, because a full lyric line can mention a piano too.
    private static func looksLikeInstrument(_ text: String) -> Bool {
        let words = text.lowercased().split { !$0.isLetter }.map(String.init)
        guard words.count <= 6 else { return false }
        return words.contains(where: instrumentWords.contains)
    }

    private static let instrumentWords: Set<String> = [
        "piano", "keys", "organ", "synth", "guitar", "guitars", "bass", "drum", "drums", "percussion",
        "strings", "violin", "viola", "cello", "brass", "trumpet", "sax", "flute", "choir",
        "riff", "strum", "strummed", "arpeggio", "arpeggios", "staccato", "legato", "pedal",
    ]
}
