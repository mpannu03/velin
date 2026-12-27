<div align="center">

<img src="assets/icons/icon.png" alt="" width="96">

# Velin

**Read PDFs. Fix PDFs. Keep them on your computer.**

A free, open-source PDF reader with ten everyday tools built in,<br>
for Windows, macOS and Linux.

[![Latest release](https://img.shields.io/github/v/release/mpannu03/velin?color=3B5BDB&label=release)](https://github.com/mpannu03/velin/releases/latest)
[![CI](https://github.com/mpannu03/velin/actions/workflows/ci.yml/badge.svg)](https://github.com/mpannu03/velin/actions/workflows/ci.yml)
[![Coverage](https://codecov.io/gh/mpannu03/velin/graph/badge.svg)](https://codecov.io/gh/mpannu03/velin)
[![License: AGPL v3](https://img.shields.io/github/license/mpannu03/velin?color=3B5BDB)](LICENSE)

**[Download](#download)** · [Features](#features) · [Privacy](#privacy) · [Build from source](#build-from-source) · [Contribute](#contributing)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/screenshots/home_dark.png">
  <img src="assets/screenshots/home_light.png" alt="Velin's Home: the book you are reading with its progress, recent books, common tools and a list of all documents">
</picture>

</div>

## Features

### Read without losing your place

Every document reopens on the page where you stopped, and tabs keep several open at once. Search the text, jump through the bookmarks, see the comments in a file, or select a word to look it up.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/screenshots/reader_dark.png">
  <img src="assets/screenshots/reader_light.png" alt="The reader showing a novel, with a selected word explained in the dictionary panel">
</picture>

### Ten tools, one click from the page

Tools start with the document you already have open, so there is no picking the same file twice.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/screenshots/tools_dark.png">
  <img src="assets/screenshots/tools_light.png" alt="The Tools page: merge, split, extract, rotate, compress, watermark, PDF to image, image to PDF, protect and unlock">
</picture>

| Arrange pages | Change the file | Lock and unlock |
| --- | --- | --- |
| **Merge** several PDFs into one | **Compress** to a smaller file | **Protect** with a password |
| **Split** one PDF into several | **Watermark** with text or an image | **Unlock** with a password you know |
| **Extract** some pages as a new PDF | **PDF to image**, page by page | |
| **Rotate** one page or all of them | **Image to PDF** from your pictures | |

### See what you are doing

Merge shows the actual pages. Click one to leave it out, move files up or down, and the button tells you how many pages you will get.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/screenshots/merge_dark.png">
  <img src="assets/screenshots/merge_light.png" alt="The Merge tool with three files, page previews with some pages left out, and the number of pages in the result">
</picture>

### At home on your desktop

- Light and dark themes that follow your system, or the one you choose
- Drop files on the window, or use "Open with"
- Keyboard shortcuts, and the native menu bar on macOS
- Your choice of how large documents open

## Download

Get the newest version from the **[latest release](https://github.com/mpannu03/velin/releases/latest)**:

| System | File to download |
| --- | --- |
| **Windows** (64-bit) | the `.exe` installer |
| **macOS** | the `.dmg` disk image |
| **Linux** (64-bit) | the `.AppImage` for any distribution, or the `.deb` for Debian and Ubuntu |

The installers are not code-signed yet, so Windows and macOS may warn you the first time you open Velin. Android and iOS versions are planned.

## Privacy

- **Your PDFs never leave your computer.** Reading and all ten tools work offline.
- **No account.**
- **One feature goes online:** the dictionary sends the word you look up to [Wiktionary](https://www.wiktionary.org).
- **Recent documents are up to you.** Turn them off or clear them in Settings.

## Build from source

You need [Flutter](https://flutter.dev) at the version pinned in [`.fvmrc`](.fvmrc) (the easiest way is [FVM](https://fvm.app)) and the desktop build tools for your system.

```sh
git clone https://github.com/mpannu03/velin.git
cd velin
fvm install
fvm flutter pub get
fvm flutter run
```

For an installable build, run `fvm flutter build windows --release` (or `macos`, `linux`).

## Contributing

Bug reports, ideas and pull requests are welcome.

- **Found a bug or miss something?** [Open an issue](https://github.com/mpannu03/velin/issues/new/choose).
- **Want to write code?** [CONTRIBUTING.md](CONTRIBUTING.md) covers the setup, the architecture and the checks.
- **Curious where it is going?** See the [roadmap](docs/ROADMAP.md) and the [design decisions](docs/decisions/README.md).
- **Found a security problem?** Please report it privately, as described in [SECURITY.md](SECURITY.md).

Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Built with

[Flutter](https://flutter.dev), [pdfrx](https://pub.dev/packages/pdfrx) and PDFium for rendering, and [pdf_manipulator](https://pub.dev/packages/pdf_manipulator) and [pdf_cos](https://pub.dev/packages/pdf_cos) for the tools. Thank you to everyone who maintains them.

## License

Velin is free software under the [GNU Affero General Public License v3.0](LICENSE).
