# Roadmap

The big picture of where Velin is going. The work itself lives in
[GitHub issues](https://github.com/mpannu03/velin/issues) grouped into
[milestones](https://github.com/mpannu03/velin/milestones); this page links
them rather than repeating them. Pick up anything in **Now**, or ask on an
issue before starting something from **Next** or **Later**.

## Now

Make the codebase safe to grow: decide the target architecture and make the
checks catch what they miss today.

- Record the target layer architecture as the first ADR
  ([#39](https://github.com/mpannu03/velin/issues/39), needs a decision)
- Parse with `package:analyzer` in the architecture tests and enforce the
  missing rules ([#40](https://github.com/mpannu03/velin/issues/40))
- Unit tests for the logic files that have none
  ([#41](https://github.com/mpannu03/velin/issues/41))

## Next

Move code to where the ADR says it belongs, and make views testable on
their own.

- Move implementations out of `core`
  ([#42](https://github.com/mpannu03/velin/issues/42))
- Each tool owns its engine contract and implementation
  ([#43](https://github.com/mpannu03/velin/issues/43))
- Page/View/ViewModel for the remaining pages
  ([#44](https://github.com/mpannu03/velin/issues/44)), then golden tests
  ([#29](https://github.com/mpannu03/velin/issues/29))
- Clear the architecture allow-lists
  ([#45](https://github.com/mpannu03/velin/issues/45)) and hard-coded text
  ([#46](https://github.com/mpannu03/velin/issues/46))
- Editor settings, dependency check and line endings
  ([#47](https://github.com/mpannu03/velin/issues/47))
- Decide on failure codes and `equatable`
  ([#48](https://github.com/mpannu03/velin/issues/48))

## Later

- iOS and Android, starting with adaptive widgets
  ([#49](https://github.com/mpannu03/velin/issues/49))
- Automated versioning and changelog with release-please
  ([#30](https://github.com/mpannu03/velin/issues/30))
