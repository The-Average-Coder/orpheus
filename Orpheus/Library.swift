import Observation
import OrpheusCore
import OrpheusStorage
import SwiftUI

/// Every song on this Mac, which one is open, and what can be undone.
@MainActor
@Observable
final class Library {
    enum Sheet: Identifiable {
        case newSong
        case details(Song)

        var id: String {
            switch self {
            case .newSong: "new"
            case .details(let song): song.id.uuidString
            }
        }
    }

    static let zoomRange = 0.4...2.0
    private static let openSongKey = "openSong"

    private(set) var allSongs: [Song] = []
    private(set) var openSongID: Song.ID?
    var sheet: Sheet?
    var problem: String?
    var zoom = 1.0

    private var histories: [Song.ID: SongHistory] = [:]
    private let store: SongStore

    init() {
        // "-dataFolder <path>" lets a development run use its own songs.
        let folder = UserDefaults.standard.string(forKey: "dataFolder").map { URL(filePath: $0) }
            ?? URL.applicationSupportDirectory.appending(path: "Orpheus/Songs")
        store = SongStore(folder: folder)
        load()
    }

    /// Songs to show, most recently changed first.
    var songs: [Song] {
        allSongs.filter { $0.deletedAt == nil }.sorted { $0.lastChangedAt > $1.lastChangedAt }
    }

    var openSong: Song? {
        allSongs.first { $0.id == openSongID && $0.deletedAt == nil }
    }

    var canUndo: Bool { openSongID.flatMap { histories[$0]?.canUndo } ?? false }

    func open(_ id: Song.ID?) {
        openSongID = id
        UserDefaults.standard.set(id?.uuidString, forKey: Self.openSongKey)
    }

    func zoom(by factor: Double) {
        zoom = (zoom * factor).clamped(to: Self.zoomRange)
    }

    // MARK: - Changing songs

    func createSong(about: String, title: String) {
        guard let song = Song(about: about, title: title) else { return }
        allSongs.append(song)
        save(song)
        open(song.id)
    }

    /// Makes a change that can be undone, and saves it straight away.
    func change(_ id: Song.ID, _ change: (inout Song) -> Void) {
        guard let index = allSongs.firstIndex(where: { $0.id == id }) else { return }
        let before = allSongs[index]
        change(&allSongs[index])
        guard allSongs[index] != before else { return }
        histories[id, default: SongHistory()].record(before)
        save(allSongs[index])
    }

    func deleteSong(_ id: Song.ID) {
        guard let index = allSongs.firstIndex(where: { $0.id == id }) else { return }
        allSongs[index].delete()
        histories[id] = nil
        save(allSongs[index])
        if openSongID == id { open(songs.first?.id) }
    }

    func undo() {
        step { $0.undo($1) }
    }

    func redo() {
        step { $0.redo($1) }
    }

    private func step(_ move: (inout SongHistory, Song) -> Song?) {
        guard let index = allSongs.firstIndex(where: { $0.id == openSongID }),
              let song = move(&histories[allSongs[index].id, default: SongHistory()], allSongs[index])
        else { return }
        allSongs[index] = song
        save(song)
    }

    // MARK: - Saving

    private func load() {
        do {
            let contents = try store.load()
            allSongs = contents.songs
            if !contents.unreadable.isEmpty {
                let names = contents.unreadable.map(\.path).joined(separator: "\n")
                problem = "Some songs couldn't be read. Their files haven't been changed:\n\(names)"
            }
        } catch {
            problem = "Your songs couldn't be opened. \(error.localizedDescription)"
        }
        let lastOpen = UserDefaults.standard.string(forKey: Self.openSongKey).flatMap(UUID.init)
        openSongID = songs.first { $0.id == lastOpen }?.id ?? songs.first?.id
    }

    private func save(_ song: Song) {
        do {
            try store.save(song)
        } catch {
            problem = "Your last change to this song couldn't be saved. \(error.localizedDescription)"
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
