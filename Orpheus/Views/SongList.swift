import OrpheusCore
import SwiftUI

struct SongList: View {
    @Environment(Library.self) private var library
    @State private var songToDelete: Song?

    var body: some View {
        VStack(spacing: 12) {
            Button { library.sheet = .newSong } label: {
                Text("New song").frame(maxWidth: .infinity)
            }
            .buttonStyle(PillButtonStyle())

            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(library.songs) { song in
                        SongRow(song: song, isOpen: song.id == library.openSongID) { library.open(song.id) }
                            .contextMenu {
                                Button("Song Details…") { library.sheet = .details(song) }
                                Button("Delete Song…", role: .destructive) { songToDelete = song }
                            }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 44) // Leaves room for the window's close, minimise and zoom buttons.
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.sidebar)
        .confirmationDialog(
            "Delete “\(songToDelete?.displayTitle ?? "")”?",
            isPresented: Binding { songToDelete != nil } set: { if !$0 { songToDelete = nil } },
            presenting: songToDelete
        ) { song in
            Button("Delete Song", role: .destructive) { library.deleteSong(song.id) }
        } message: { song in
            Text("“\(song.about)” and all its ideas will be removed. You can't undo this.")
        }
    }
}

private struct SongRow: View {
    let song: Song
    let isOpen: Bool
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 1) {
                Text(song.displayTitle)
                    .font(Theme.sans(17, .semibold))
                    .lineLimit(1)
                Text(song.about)
                    .font(Theme.sans(14))
                    .foregroundStyle(Theme.quietText)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(isOpen ? Theme.raised : .clear, in: .rect(cornerRadius: 10))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}

extension Song {
    var displayTitle: String { title ?? "No title yet" }
}
