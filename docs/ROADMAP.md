# Roadmap

The big picture of where Velin is going. The work itself lives in
[GitHub issues](https://github.com/mpannu03/velin/issues) grouped into
[milestones](https://github.com/mpannu03/velin/milestones); this page links
them rather than repeating them. Pick up anything in **Now**, or ask on an
issue before starting something from **Later**.

## Now

- Highlights and comments in the Reader, saved into the PDF
  ([#139](https://github.com/mpannu03/velin/issues/139))

## Next

- Organize pages: a tool to reorder, delete, rotate and insert pages visually
  ([#143](https://github.com/mpannu03/velin/issues/143))

## Later

- iOS and Android, starting with adaptive widgets
  ([#49](https://github.com/mpannu03/velin/issues/49))
- Golden tests for the mobile layouts, after the adaptive widgets
  ([#103](https://github.com/mpannu03/velin/issues/103))
- A website that presents Velin and links the downloads, built with Astro on
  GitHub Pages ([ADR 0006](decisions/0006-no-web-app.md))

## Done

- Target layer architecture recorded as
  [ADR 0001](decisions/0001-layer-architecture.md) and
  [ADR 0002](decisions/0002-run-in-background-in-core.md)
  ([#39](https://github.com/mpannu03/velin/issues/39)), and enforced by the architecture tests
  ([#40](https://github.com/mpannu03/velin/issues/40))
- Unit tests for the logic files that had none
  ([#41](https://github.com/mpannu03/velin/issues/41))
- Implementations moved out of `core`
  ([#42](https://github.com/mpannu03/velin/issues/42))
- Each PDF tool owns its engine contract and implementation
  ([#43](https://github.com/mpannu03/velin/issues/43))
- Each page's ViewModel split into data and Actions
  ([#44](https://github.com/mpannu03/velin/issues/44))
- Stable failure codes and `equatable` for value equality
  ([#48](https://github.com/mpannu03/velin/issues/48))
- Golden (screenshot) tests with alchemist
  ([#29](https://github.com/mpannu03/velin/issues/29))
- An architecture test that views take only a data ViewModel and Actions
  ([#96](https://github.com/mpannu03/velin/issues/96))
- Decrypting an unencrypted PDF fails instead of succeeding
  ([#72](https://github.com/mpannu03/velin/issues/72))
- Value equality for the document capability types
  ([#95](https://github.com/mpannu03/velin/issues/95))
- Controls no longer clip their text at a large system text scale
  ([#102](https://github.com/mpannu03/velin/issues/102))
- The architecture allow-lists are empty
  ([#45](https://github.com/mpannu03/velin/issues/45))
- Hard-coded UI text moved to `app_en.arb`
  ([#46](https://github.com/mpannu03/velin/issues/46))
- Editor settings, dependency check and line endings
  ([#47](https://github.com/mpannu03/velin/issues/47))
- Redesign of the desktop UI
  ([#123](https://github.com/mpannu03/velin/issues/123))
- Golden test for the Tools page
  ([#104](https://github.com/mpannu03/velin/issues/104))
- Settings page: theme, opening zoom and recent documents
  ([#126](https://github.com/mpannu03/velin/issues/126))
- Automated versioning and changelog with release-please
  ([#30](https://github.com/mpannu03/velin/issues/30))
