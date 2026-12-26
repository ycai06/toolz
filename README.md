# Toolz

Toolz combines media conversion, image editing, text utilities and local file transfers on macOS, Linux and Windows.

[Windows x64](https://github.com/ycai06/toolz/releases/download/desktop-1.24.1/Toolz-Windows-x64.zip) · [Linux x86-64](https://github.com/ycai06/toolz/releases/download/desktop-1.24.1/Toolz-Linux-x86_64.tar.gz) · [macOS Apple Silicon](https://github.com/ycai06/toolz/releases/download/v1.24.1/Toolz-macOS.zip) · [Releases](https://github.com/ycai06/toolz/releases)

[Desktop checksums](https://github.com/ycai06/toolz/releases/download/desktop-1.24.1/SHA256SUMS) · [Proposed tools](docs/tool-ideas.md)

## Windows x64

Extract all of `Toolz-Windows-x64.zip` and open `Toolz.exe`. Keep the DLLs and tools folder beside it. This portable build is unsigned. Settings live in `%APPDATA%\Toolz`. Clip buffering is opt-in. Use the tray menu to quit.

## Linux x86-64

Extract `Toolz-Linux-x86_64.tar.gz` and run `./Toolz/toolz` on a desktop with glibc 2.35 or newer, ALSA, OpenGL and X11 or Wayland. Install FFmpeg, Node.js and yt-dlp on PATH for media and online tools. Optional AI models and ONNX Runtime are not included. Use `./Toolz/toolz --help` for CLI options.

## Game clips (development builds on Windows and Linux)

Open **Clipping**, check the selected display and audio, then turn clips on. New profiles default to **Only while gaming**, 30 seconds, system audio on and microphone off. Enable auto-start clips if you want Toolz to wait for a game each time it opens. Saved hotkeys and Windows capture preferences take precedence.

- **Ctrl+Alt+F8** arms or disarms replay. **F8** saves the recent buffer to the output folder’s `Clips` directory and keeps replay running. Existing installs may use **Ctrl+Alt+F10**. Save before quitting the game. Unsaved history is discarded on shutdown.
- **Windows** uses visible game windows, known game libraries and Game Bar entries. Eco replay caps the buffer at 15 FPS and 5 Mb/s by default. Choose 30 or 60 FPS for smoother clips at higher cost.
- **Linux** game mode requires `gpu-screen-recorder` with GPU encoding. Toolz checks for native Steam games and Wine/Proton executables in Steam libraries about every two seconds. Add exact executable names separated by commas for other games. If global shortcuts are unavailable, assign `/absolute/path/to/toolz --trigger clip` to F8 in the desktop while Toolz is running. Turning off game-only mode allows continuous desktop replay, including the X11 FFmpeg fallback.

Detection controls when the selected source is buffered. It can miss games or match other programs in game directories. Switching away from a game can capture other windows and system sounds. Stop clipping before accessing private content. Manual recordings run independently of game detection.

## Install on macOS

1. Unzip the download and move Toolz.app to Applications.
2. Install the external media and online tools with Homebrew using `brew install ffmpeg node yt-dlp`.
3. Open Toolz. The build is locally signed and has not been notarized by Apple. macOS may block downloaded builds. You can also build from source below.

New installations save output to `~/Toolz`. Existing QUANT preferences are read on first use if present. Toolz writes its own settings under `~/Library/Application Support/Toolz`.

## Mac support

This beta exposes 84 of the original 103 tools. Recording and screenshots open Apple's Screenshot toolbar. Choose the mode and destination there. Instant replay, remote input, the audio mixer, OCR and AI background removal are among the features excluded from this build. Some online services depend on third-party availability. The full catalog has not been tested end to end.

## Text tools in the Windows and Linux releases

**Clean lines** trims whitespace and skips blank lines. Choose **Duplicates only** to see each repeated line once, in order of first appearance. Matching is case-sensitive. **Sort and deduplicate** produces a sorted list of unique entries. **Sort descending** sorts from high to low, while **Reverse order** flips the original sequence without sorting.

**JSON formatter** reports the line and column of a syntax error. You can clear invalid input directly or edit it to refresh the preview.

## Build on Linux or Windows

See the [native packaging workflow](.github/workflows/desktop.yml) for the tested commands. Linux needs Rust, pkg-config and ALSA development headers. Run `cargo build --locked --release --bin quant-linux`. Windows needs Rust MSVC, Visual Studio C++ build tools and the Windows SDK. Restore the pinned dependencies with `restore-tools.ps1` as shown in the workflow, then run `sestavit.ps1` and `portable.ps1`.

## Build on macOS

Use Apple Silicon, Xcode Command Line Tools, current stable Rust and the Homebrew dependencies above.

```sh
git clone https://github.com/ycai06/toolz.git
cd toolz
./packaging/macos/build.sh
```

The build script checks the local signature and dependencies and writes `dist/Toolz-macOS.zip`. The shared Rust frontend retains its upstream Cargo target name, `quant-linux`.

## Credits

Toolz is an independent desktop adaptation of [noqter/QUANT v1.24.1](https://github.com/noqter/QUANT/tree/4d9a823c13bc51b5db1326f2fc35e24f56b58af8). Copyright © 2026 noqter and QUANT contributors. See the [MIT license](LICENSE), [third-party notices](THIRD_PARTY.md) and [original documentation](UPSTREAM.md). The upstream Windows and Linux instructions refer to QUANT.
