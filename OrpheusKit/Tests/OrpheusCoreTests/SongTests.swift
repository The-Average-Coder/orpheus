import Foundation
import OrpheusCore
import Testing

struct SongTests {
    let start = Date(timeIntervalSince1970: 1000)
    let later = Date(timeIntervalSince1970: 2000)
    let origin = CanvasPoint(x: 0, y: 0)

    func makeSong() throws -> Song {
        try #require(Song(about: "Leaving town late", now: start))
    }

    @Test func needsADescriptionButNoTitle() throws {
        #expect(Song(about: "  \n") == nil)
        #expect(try makeSong().title == nil)
        #expect(Song(about: "x", title: "  ")?.title == nil)
    }

    @Test func ignoresAnEmptyIdea() throws {
        var song = try makeSong()
        let id = song.addCard("   ", at: origin)
        #expect(id == nil)
        #expect(song.cards.isEmpty)
    }

    @Test func movingACardBringsItToTheFrontAndKeepsItOnTheCanvas() throws {
        var song = try makeSong()
        let first = try song.requireCard("one", at: origin, now: start)
        song.addCard("two", at: origin, now: start)
        song.moveCard(first, to: CanvasPoint(x: -20, y: 50), now: later)
        #expect(song.cards.map(\.text) == ["two", "one"])
        #expect(song.cards.last?.position == CanvasPoint(x: 0, y: 50))
        #expect(song.lastChangedAt == later)
    }

    @Test func editingGuessesTheKindAgainUntilThePersonChoosesOne() throws {
        var song = try makeSong()
        let id = try song.requireCard("Am F", at: origin)
        song.editCard(id, text: "Porch light on")
        #expect(song.cards[0].kind == .lyric)
        song.setKind(.note, ofCard: id)
        song.editCard(id, text: "C G")
        #expect(song.cards[0].kind == .note)
    }

    @Test func choosingTheGuessedKindStillCountsAsAChoice() throws {
        var song = try makeSong()
        let id = try song.requireCard("Am F", at: origin)
        song.setKind(.chords, ofCard: id)
        song.editCard(id, text: "Porch light on")
        #expect(song.cards[0].kind == .chords)
    }

    @Test func editingToNothingChangesNothing() throws {
        var song = try makeSong()
        let id = try song.requireCard("one", at: origin, now: start)
        let before = song
        song.editCard(id, text: " ", now: later)
        #expect(song == before)
    }

    @Test func deletedCardsAreHiddenButKept() throws {
        var song = try makeSong()
        let id = try song.requireCard("one", at: origin)
        song.deleteCard(id)
        #expect(song.cards.isEmpty)
        #expect(song.allCards.count == 1)
    }
}

struct SongHistoryTests {
    let start = Date(timeIntervalSince1970: 1000)
    let later = Date(timeIntervalSince1970: 2000)

    @Test func undoAndRedoAnAddedCard() throws {
        var song = try #require(Song(about: "x", now: start))
        var history = SongHistory()
        history.record(song)
        song.addCard("one", at: CanvasPoint(x: 0, y: 0), now: start)

        song = try history.requireUndo(song, now: later)
        #expect(song.cards.isEmpty)
        #expect(song.allCards.first?.deletedAt == later)
        #expect(!history.canUndo)

        song = try history.requireRedo(song, now: later)
        #expect(song.cards.map(\.text) == ["one"])
        #expect(!history.canRedo)
    }

    @Test func undoingIsDatedNowButLeavesOtherCardsAlone() throws {
        var song = try #require(Song(about: "x", now: start))
        let moved = try song.requireCard("moved", at: CanvasPoint(x: 0, y: 0), now: start)
        song.addCard("still", at: CanvasPoint(x: 0, y: 0), now: start)
        var history = SongHistory()
        history.record(song)
        song.moveCard(moved, to: CanvasPoint(x: 9, y: 9), now: start)

        song = try history.requireUndo(song, now: later)
        #expect(song.cards.first { $0.text == "moved" }?.changedAt == later)
        #expect(song.cards.first { $0.text == "moved" }?.position == CanvasPoint(x: 0, y: 0))
        #expect(song.cards.first { $0.text == "still" }?.changedAt == start)
    }

    @Test func aNewChangeClearsRedo() throws {
        var song = try #require(Song(about: "x"))
        var history = SongHistory()
        history.record(song)
        song.changeDetails(about: "y", title: "")
        song = try history.requireUndo(song)
        #expect(song.about == "x")
        history.record(song)
        #expect(!history.canRedo)
    }
}

struct PlacementTests {
    let visible = CanvasArea(x: 100, y: 200, width: 600, height: 400)

    @Test func startsAtTheTopLeftOfWhatIsVisible() {
        let spot = Placement.freeSpot(width: 200, height: 80, in: visible, avoiding: [])
        #expect(spot == CanvasPoint(x: 116, y: 216))
    }

    @Test func avoidsOtherCards() {
        let card = CanvasArea(x: 116, y: 216, width: 200, height: 80)
        let spot = Placement.freeSpot(width: 200, height: 80, in: visible, avoiding: [card])
        #expect(spot.x >= 332 || spot.y >= 312)
    }

    @Test func usesTheMiddleWhenEverythingIsTaken() {
        let spot = Placement.freeSpot(width: 200, height: 80, in: visible, avoiding: [visible])
        #expect(spot == CanvasPoint(x: 300, y: 360))
    }
}

// #require can't call a mutating function itself.

extension Song {
    fileprivate mutating func requireCard(
        _ text: String, at position: CanvasPoint, now: Date = .now
    ) throws -> Card.ID {
        let id = addCard(text, at: position, now: now)
        return try #require(id)
    }
}

extension SongHistory {
    fileprivate mutating func requireUndo(_ current: Song, now: Date = .now) throws -> Song {
        let song = undo(current, now: now)
        return try #require(song)
    }

    fileprivate mutating func requireRedo(_ current: Song, now: Date = .now) throws -> Song {
        let song = redo(current, now: now)
        return try #require(song)
    }
}
