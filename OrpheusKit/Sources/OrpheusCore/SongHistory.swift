import Foundation

/// The steps that can be undone and redone in one song.
public struct SongHistory: Sendable {
    private static let limit = 100
    private var past: [Song] = []
    private var future: [Song] = []

    public init() {}

    public var canUndo: Bool { !past.isEmpty }
    public var canRedo: Bool { !future.isEmpty }

    /// Call with the song as it was just before each change.
    public mutating func record(_ song: Song) {
        past.append(song)
        if past.count > Self.limit { past.removeFirst() }
        future = []
    }

    public mutating func undo(_ current: Song, now: Date = .now) -> Song? {
        guard let earlier = past.popLast() else { return nil }
        future.append(current)
        return current.reverted(to: earlier, now: now)
    }

    public mutating func redo(_ current: Song, now: Date = .now) -> Song? {
        guard let later = future.popLast() else { return nil }
        past.append(current)
        return current.reverted(to: later, now: now)
    }
}
