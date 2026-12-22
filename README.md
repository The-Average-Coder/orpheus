# Orpheus

A canvas for songwriting. Each song has its own canvas: throw down lyrics, chords, melodies and any other idea as cards, then move them around until they become something you can play.

## Running it on a Mac

You need macOS 15 or later and [Xcode](https://developer.apple.com/xcode/) 16 or later.

1. Open `Orpheus.xcodeproj` in Xcode.
2. Choose **Product > Run**, or press Command-R.

No Apple Developer membership is needed to run it on your own Mac.

## Using it

- **New song:** Command-N. Say roughly what it might be about; the title can wait.
- **Add an idea:** type it in the bar and press Return. Orpheus guesses what kind of idea it is.
- **Change the kind:** click the small label on the card, such as "Lyric".
- **Edit:** double-click a card.
- **Move:** drag a card. Scroll to move around the canvas, and pinch or press Command-plus and Command-minus to zoom.
- **Delete:** select a card and press Delete. Command-Z brings it back.

Songs are saved on the Mac as you go, one file each, in the app's own Application Support folder.

## How the code is organised

- `OrpheusKit/Sources/OrpheusCore`: songs, cards, undo, and guessing a card's kind. No screens.
- `OrpheusKit/Sources/OrpheusStorage`: saving songs on the device.
- `Orpheus`: the Mac app.

Run the tests with `swift test --package-path OrpheusKit`.

## Fonts

Instrument Sans and Newsreader are included under the SIL Open Font License. Their licences are in `Orpheus/Fonts`.
