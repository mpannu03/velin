# Roadmap

The big picture of where Velin is going. The work itself lives in
[GitHub issues](https://github.com/mpannu03/velin/issues) grouped into
[milestones](https://github.com/mpannu03/velin/milestones); this page links
them rather than repeating them. Pick up anything in **Now**, or ask on an
issue before starting something from **Next** or **Later**.

## Now

Make views testable on their own.

- Golden (screenshot) tests with alchemist
  ([#29](https://github.com/mpannu03/velin/issues/29))
- An architecture test that views take only a data ViewModel and Actions
  ([#96](https://github.com/mpannu03/velin/issues/96), needs a decision on
  the document viewer slot)
- Decrypting an unencrypted PDF should fail, not succeed
  ([#72](https://github.com/mpannu03/velin/issues/72))

## Next

- Clear the architecture allow-lists
  ([#45](https://github.com/mpannu03/velin/issues/45)) and hard-coded text
  ([#46](https://github.com/mpannu03/velin/issues/46))
- Value equality for the document capability types
  ([#95](https://github.com/mpannu03/velin/issues/95))
- Editor settings, dependency check and line endings
  ([#47](https://github.com/mpannu03/velin/issues/47))

## Later

- iOS and Android, starting with adaptive widgets
  ([#49](https://github.com/mpannu03/velin/issues/49))
- Automated versioning and changelog with release-please
  ([#30](https://github.com/mpannu03/velin/issues/30))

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
