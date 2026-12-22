import SwiftUI

/// Asks what a song might be about, for a new song or an existing one.
struct SongDetailsSheet: View {
    let heading: String
    let action: String
    let save: (_ about: String, _ title: String) -> Void

    @State private var about: String
    @State private var title: String
    @FocusState private var isAboutFocused: Bool
    @Environment(\.dismiss) private var dismiss

    init(
        heading: String, action: String, about: String = "", title: String = "",
        save: @escaping (_ about: String, _ title: String) -> Void
    ) {
        self.heading = heading
        self.action = action
        self.save = save
        _about = State(initialValue: about)
        _title = State(initialValue: title)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            field("What might it be about?", text: $about, prompt: "A line is enough", size: 22, isMain: true)
                .focused($isAboutFocused)
            field("Title, if you have one", text: $title, prompt: "It can wait", size: 16, isMain: false)
            HStack(spacing: 8) {
                Spacer()
                Button("Cancel") { dismiss() }
                    .buttonStyle(PillButtonStyle(isProminent: false))
                    .keyboardShortcut(.cancelAction)
                Button(action) {
                    save(about, title)
                    dismiss()
                }
                .buttonStyle(PillButtonStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(about.allSatisfy(\.isWhitespace))
            }
        }
        .padding(32)
        .frame(width: 520)
        .foregroundStyle(Theme.text)
        .background(Theme.raised)
        .accessibilityLabel(heading)
        .onAppear { isAboutFocused = true }
    }

    private func field(
        _ label: String, text: Binding<String>, prompt: String, size: CGFloat, isMain: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(Theme.sans(size, .semibold))
            TextField(label, text: text, prompt: Text(prompt).foregroundStyle(Theme.quietText))
                .textFieldStyle(.plain)
                .font(Theme.sans(18))
                .padding(.horizontal, 16)
                .frame(height: 52)
                .background(Theme.canvas, in: .rect(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(isMain ? Theme.accent : Theme.outline, lineWidth: isMain ? 2 : 1)
                }
        }
    }
}
