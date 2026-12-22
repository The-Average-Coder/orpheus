import CoreText
import OrpheusCore
import SwiftUI

/// The "Late session" look: dark plum, with words and chords the brightest things on screen.
enum Theme {
    static let canvas = Color(hex: 0x241628)
    static let sidebar = Color(hex: 0x1A0F1D)
    static let raised = Color(hex: 0x3D2744)
    static let line = Color(hex: 0x3D2744)
    static let outline = Color(hex: 0x8D7193)
    static let text = Color(hex: 0xF7EEF6)
    static let quietText = Color(hex: 0xBFA8C2)
    static let accent = Color(hex: 0xFF9FB2)
    static let onAccent = Color(hex: 0x2A0F1A)
    static let selected = Color(hex: 0xF7EEF6)
    static let onSelected = Color(hex: 0x241628)
    static let onSelectedQuiet = Color(hex: 0x66506B)

    enum Weight: String {
        case regular = "Regular"
        case medium = "Medium"
        case semibold = "SemiBold"
        case bold = "Bold"
    }

    static func sans(_ size: CGFloat, _ weight: Weight = .regular) -> Font {
        .custom("InstrumentSans-\(weight.rawValue)", size: size)
    }

    /// The book typeface, kept for lyrics.
    static func serif(_ size: CGFloat) -> Font {
        .custom("Newsreader-Regular", size: size)
    }

    static func registerFonts() {
        let fonts = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        CTFontManagerRegisterFontURLs(fonts as CFArray, .process, true, nil)
    }
}

/// How each kind of idea looks on the canvas.
extension CardKind {
    var name: String {
        switch self {
        case .lyric: "Lyric"
        case .chords: "Chords"
        case .melody: "Melody"
        case .instrument: "Instrument"
        case .note: "Note"
        }
    }

    var fill: Color {
        switch self {
        case .lyric: Color(hex: 0x412A48)
        case .chords: Color(hex: 0x5A2438)
        case .melody: Color(hex: 0x23405A)
        case .instrument: Color(hex: 0x3A4427)
        case .note: Theme.canvas
        }
    }

    var textColor: Color {
        switch self {
        case .lyric: Theme.text
        case .chords: Color(hex: 0xFFC2CE)
        case .melody: Color(hex: 0xB9DEFF)
        case .instrument: Color(hex: 0xD9EAB4)
        case .note: Color(hex: 0xD9C7DC)
        }
    }

    var labelColor: Color {
        switch self {
        case .lyric: Color(hex: 0xCDB6D0)
        case .chords: Color(hex: 0xF0A6B5)
        case .melody: Color(hex: 0x9CC6EA)
        case .instrument: Color(hex: 0xC0D398)
        case .note: Theme.quietText
        }
    }

    var font: Font {
        switch self {
        case .lyric: Theme.serif(20)
        case .chords: Theme.sans(24, .bold)
        case .melody: Theme.sans(22, .bold)
        case .instrument, .note: Theme.sans(17, .medium)
        }
    }

    /// Chords and notes are read one symbol at a time, so they get room between them.
    var wordSpacing: String {
        switch self {
        case .chords, .melody: "   "
        case .lyric, .instrument, .note: " "
        }
    }
}

struct PillButtonStyle: ButtonStyle {
    var isProminent = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.sans(16, .semibold))
            .foregroundStyle(isProminent ? Theme.onAccent : Theme.text)
            .padding(.horizontal, 20)
            .frame(minHeight: 44)
            .background(isProminent ? Theme.accent : .clear, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
