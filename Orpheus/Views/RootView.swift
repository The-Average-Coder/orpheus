import OrpheusCore
import SwiftUI

struct RootView: View {
    @Environment(Library.self) private var library

    var body: some View {
        @Bindable var library = library
        HStack(spacing: 0) {
            SongList()
                .frame(width: 248)
            Group {
                if let song = library.openSong {
                    SongView(song: song)
                        .id(song.id)
                } else {
                    NoSongs()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(Theme.text)
        .background(Theme.canvas)
        .ignoresSafeArea()
        .sheet(item: $library.sheet) { sheet in
            switch sheet {
            case .newSong:
                SongDetailsSheet(heading: "New song", action: "Start this song") { about, title in
                    library.createSong(about: about, title: title)
                }
            case .details(let song):
                SongDetailsSheet(
                    heading: "Song details", action: "Save", about: song.about, title: song.title ?? ""
                ) { about, title in
                    library.change(song.id) { $0.changeDetails(about: about, title: title) }
                }
            }
        }
        .alert(
            "Something went wrong",
            isPresented: Binding { library.problem != nil } set: { if !$0 { library.problem = nil } }
        ) {
        } message: {
            Text(library.problem ?? "")
        }
    }
}

private struct NoSongs: View {
    @Environment(Library.self) private var library

    var body: some View {
        VStack(spacing: 12) {
            Text("Nothing here yet.")
                .font(Theme.serif(30))
            Text("Every song starts with a rough idea of what it might be about.")
                .font(Theme.sans(16))
                .foregroundStyle(Theme.quietText)
            Button("New song") { library.sheet = .newSong }
                .buttonStyle(PillButtonStyle())
                .padding(.top, 12)
        }
    }
}
