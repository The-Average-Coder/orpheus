import Foundation
import OrpheusCore
import OrpheusStorage
import Testing

struct SongStoreTests {
    let folder = FileManager.default.temporaryDirectory.appending(path: "OrpheusTests-\(UUID().uuidString)")

    @Test func savesAndLoadsASong() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        var song = try #require(Song(about: "Leaving town late", title: "Night Bus"))
        song.addCard("Am F C G", at: CanvasPoint(x: 10.5, y: 20))
        let store = SongStore(folder: folder)
        try store.save(song)
        #expect(try store.load().songs == [song])
    }

    @Test func startsEmpty() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        #expect(try SongStore(folder: folder).load().songs.isEmpty)
    }

    @Test(arguments: ["not a song", #"{"version": 99, "song": {}}"#])
    func reportsFilesItCannotReadAndLeavesThemAlone(_ text: String) throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SongStore(folder: folder)
        try store.save(try #require(Song(about: "x")))
        let broken = folder.appending(path: "broken.json")
        try Data(text.utf8).write(to: broken)

        let contents = try store.load()
        #expect(contents.songs.count == 1)
        #expect(contents.unreadable.map(\.lastPathComponent) == ["broken.json"])
        #expect(try Data(contentsOf: broken) == Data(text.utf8))
    }
}
