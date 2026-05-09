# MacPreview Studio

MacPreview Studio is an open-source macOS document preview and markup app built with SwiftUI, AppKit, and PDFKit. The goal is simple: keep the speed of Apple Preview, then add the tools people expect from a modern PDF/image editor.

> Early prototype: usable for testing and contributions, not yet a polished App Store release.

## Why This Exists

Apple Preview is fast, but many users still need easier drawing, signing, underlining, redaction-style blocks, canvas creation, and image/PDF markup in one focused workspace. MacPreview Studio is a community-friendly attempt to build that.

## Features

- Open PDFs and common image formats.
- Scroll PDFs in `Select` mode.
- Edit PDFs with native PDF annotations.
- Add pen strokes, highlights, text, boxes, ovals, arrows, and redaction blocks.
- Use `Pen Mode` for `Draw`, `Sign`, and `Underline`.
- Export edited PDFs.
- Create a blank canvas.
- Mark up images and canvases with drawing tools.
- Use quick color swatches or the macOS color picker.
- Use spellchecked text input for PDF text annotations.
- Switch to fullscreen-style editing.
- Jump back to recently opened files.

## Screenshots

Screenshots are coming soon. If you try the app, please open an issue or PR with screenshots from your Mac.

## Requirements

- macOS 14 or newer.
- Swift 6 toolchain.
- Xcode recommended for development.

## Download The App

The easiest way for non-developers is a `.dmg` from GitHub Releases.

1. Open the latest release: https://github.com/hardikdhingra150/Mac-Preview-Studio/releases/latest
2. Download `MacPreview-Studio.dmg`.
3. Open the DMG and drag `MacPreview Studio.app` to Applications.
4. Launch the app.

Note: early builds are not Apple-notarized yet. macOS may warn that the app is from an unidentified developer. A paid Apple Developer account is needed for proper signing/notarization.

## Run Locally

```bash
git clone https://github.com/hardikdhingra150/Mac-preview_studio.git
cd Mac-preview_studio
swift run MacPreviewStudio
```

If Swift complains about the selected developer tools, install full Xcode and run:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## PDF Editing Workflow

1. Open a PDF.
2. Stay in `Select` mode when you want to scroll normally.
3. Choose `Pen`, then select `Draw`, `Sign`, or `Underline` in `Pen Mode`.
4. Use `Text`, `Box`, `Oval`, `Arrow`, `Redact`, or `Eraser` for more PDF annotations.
5. Click `Export PDF` to save an edited copy.

## Current Limitations

- Redaction currently adds a black cover annotation. It is not yet secure content removal.
- PDF editing is annotation-based, not full text/content editing.
- No signed `.app` release yet, so most users should build from source for now.
- App Store publishing requires Apple Developer Program membership.

## Roadmap

- Signed downloadable `.app` release.
- Proper app icon and screenshot gallery.
- Secure PDF redaction.
- Better page thumbnails and navigation.
- Undo/redo for PDF annotations.
- Drag-to-move annotations.
- Crop, resize, merge, split, and reorder PDF pages.
- OCR for scanned documents.
- GitHub Releases with prebuilt artifacts.

## Contributing

Contributions are welcome. Good first tasks:

- Test PDF scrolling/editing on different macOS versions.
- Improve the UI polish.
- Add screenshots.
- Fix annotation placement bugs.
- Improve README and onboarding.
- Package a signed release when Apple Developer signing is available.

Please open an issue before large changes so we can keep the direction clear.

## Star The Project

If you want an open-source Preview alternative for Mac, please star the repo. Stars help more developers discover the project and make it easier to attract contributors.

## License

MIT License. See [LICENSE](LICENSE).
