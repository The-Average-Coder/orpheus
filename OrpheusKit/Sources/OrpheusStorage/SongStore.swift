import Foundation
import OrpheusCore

/// Keeps each song in its own file on this device.
public struct SongStore: Sendable {
    public struct Contents: Sendable {
        public var songs: [Song]
        /// Files that couldn't be read. They are left untouched, so nothing in them is lost.
        public var unreadable: [URL]
    }

    /// Lets a later version of Orpheus recognise files written by this one.
    private struct File: Codable {
        static let currentVersion = 1
        var version: Int
        var song: Song
    }

    private struct NewerVersion: Error {}

    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    public func load() throws -> Contents {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let files = try FileManager.default
            .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }

        var contents = Contents(songs: [], unreadable: [])
        for url in files {
            do {
                let file = try JSONDecoder().decode(File.self, from: Data(contentsOf: url))
                guard file.version <= File.currentVersion else { throw NewerVersion() }
                contents.songs.append(file.song)
            } catch {
                contents.unreadable.append(url)
            }
        }
        return contents
    }

    public func save(_ song: Song) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(File(version: File.currentVersion, song: song))
        try data.write(to: folder.appending(path: "\(song.id.uuidString).json"), options: .atomic)
    }
}
