<img src="tray.png" width="80" alt="">

# Toolz for macOS

Toolz combines media conversion, image editing, text utilities and local file transfers in one Apple Silicon app.

[Download Toolz for Apple Silicon](https://github.com/ycai06/toolz/releases/latest/download/Toolz-macOS.zip) · [Releases](https://github.com/ycai06/toolz/releases)

## Install

1. Unzip the download and move Toolz.app to Applications.
2. Install the external media and online tools with Homebrew using `brew install ffmpeg node yt-dlp`.
3. Open Toolz. The build is locally signed and has not been notarized by Apple. macOS may block downloaded builds. You can also build from source below.

New installations save output to `~/Toolz`. Toolz writes its own settings under `~/Library/Application Support/Toolz`.

## Mac support

This beta exposes 84 of the original 103 tools. Recording and screenshots open Apple's Screenshot toolbar. Choose the mode and destination there. Instant replay, remote input, the audio mixer, OCR and AI background removal are among the features excluded from this build. Some online services depend on third-party availability. The full catalog has not been tested end to end.

## Text tools

**Clean lines** trims whitespace and skips blank lines. Choose **Duplicates only** to see each repeated line once, in order of first appearance. Matching is case-sensitive. **Sort and deduplicate** produces a sorted list of unique entries. **Sort descending** sorts from high to low, while **Reverse order** flips the original sequence without sorting.

**JSON formatter** reports the line and column of a syntax error. You can clear invalid input directly or edit it to refresh the preview.

## Build

Use Apple Silicon, Xcode Command Line Tools, current stable Rust and the Homebrew dependencies above.

```sh
git clone https://github.com/ycai06/toolz.git
cd toolz
./packaging/macos/build.sh
```

The build script checks the local signature and dependencies and writes `dist/Toolz-macOS.zip`.

## License

See the [MIT license](LICENSE) and [third-party notices](THIRD_PARTY.md).
