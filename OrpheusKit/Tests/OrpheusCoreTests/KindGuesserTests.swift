import OrpheusCore
import Testing

struct KindGuesserTests {
    @Test(arguments: [
        "Am F C G", "Dm Bb F", "F#m7 | Bsus4 | E", "Cmaj7 - Am7 - D/F#", "Gadd9", "C5 D5 G5", "G6 A7",
        "Bm7b5 E7", "A C G",
    ])
    func chords(_ text: String) {
        #expect(KindGuesser.guess(text) == .chords)
    }

    @Test(arguments: ["e g a g", "E4 G4 A4 G4", "A4 B4 C5", "c# e f#"])
    func melodies(_ text: String) {
        #expect(KindGuesser.guess(text) == .melody)
    }

    @Test(arguments: ["Slow piano, left hand only", "Muted guitar", "Strings come in here"])
    func instruments(_ text: String) {
        #expect(KindGuesser.guess(text) == .instrument)
    }

    @Test(arguments: ["Title: Night Bus?", "Feels like 2am in November", "sounds like rain"])
    func notes(_ text: String) {
        #expect(KindGuesser.guess(text) == .note)
    }

    @Test(arguments: [
        "Porch light on for no one", "A bad cab", "Goodbye", "Am I the only one",
        "There was a piano in the hall we never played",
    ])
    func lyrics(_ text: String) {
        #expect(KindGuesser.guess(text) == .lyric)
    }
}
