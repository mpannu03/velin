# 0001. Layer architecture: contracts in core, features own their code

- Status: Accepted, amended by [0002](0002-run-in-background-in-core.md)
- Date: 2026-12-11
- Issue: [#39](https://github.com/mpannu03/velin/issues/39)

## Context

Velin is feature-first: user-facing code lives in `lib/features/<name>`. Code
that several features need sits in shared top-level layers (`core`, `data`,
`engine`, `services`, `shared`), and `test/architecture/architecture_test.dart`
checks which layer may import which.

Repo-wide repositories went into `core` (contract) and `data`
(implementation): `DocumentRepository`, `RecentDocumentRepository` and
`ThumbnailRepository`. That works and stays. Over time, though, the shared
layers drifted:

- `core` holds implementations as well as contracts: `RecentDocumentService`
  (timers, thumbnail rendering; it imports `engine`, the one allow-listed
  layer violation), window placement, the file-manager launcher, the log
  file writer, `TaskManager` and `SafeFileWriter`. Code that does I/O cannot
  be swapped for a fake, and `core` is no longer the stable bottom layer.
- `DocumentServiceImpl` coordinates the file picker and the repository but
  lives in `data`.
- The ten PDF tool engines and their input models live in `engine/tools`,
  although each is used by exactly one tool sub-feature. The cubits depend
  on the concrete classes, so features import `engine` 37 times and a tool
  cannot be understood or changed inside its own folder.

## Decision

Each layer has one job, and imports only point down this list:

| Layer | Holds | May import |
| --- | --- | --- |
| `app`, `main.dart` | Composition root: DI (`app/di`), router, shell | everything |
| `features` | User-facing features (below) | `core`, `shared`, `services`, `l10n`, other features' barrels |
| `shared` | Theme tokens, shared widgets, effects | `core`, `l10n` |
| `services` | App-level coordinators used by several features: `RecentDocumentService`, `DocumentService`, `TaskManager` | `core` |
| `data` | Implementations of repo-wide repositories (drift, files) | `core` |
| `engine` | Shared PDF infrastructure: document engine, page rendering, background isolates | `core` |
| `platform` (new) | OS integrations: window placement, file manager, open-files channel, file picker, log file writer | `core` |
| `core` | Contracts (`abstract interface class`), pure domain types, `Result`/`AppFailure`, the get_it locator | nothing else |

Rules:

1. **`core` holds contracts and pure types only.** No `dart:io` side effects
   and no state beyond value objects. Anything a feature or service needs
   from `data`, `engine` or `platform` is reached through a `core` contract
   and wired in `app/di`.
2. **Repo-wide repositories keep their current shape**: contract in `core`,
   implementation in `data`.
3. **Coordinators go to `services`.** A class that combines several
   contracts to serve more than one feature (`RecentDocumentService`,
   `DocumentService`, `TaskManager`) is a service, not a repository and not
   core.
4. **Features own the code only they use.** A tool sub-feature holds its
   input model and engine interface in `domain/` and the pdf_manipulator
   implementation in `data/`. Code moves to a shared layer only when a
   second feature needs it.
5. **Features never import `data`, `engine` or `platform`.** They get
   implementations through `core` contracts injected by `app/di`.
6. **`presentation/` only with `domain/` or `data/`.** A feature that gains
   `domain/` or `data/` groups `bloc`, `view`, `widgets` and `layout` under
   `presentation/`. Inside it, `presentation` never imports `data`, and
   `domain` imports no Flutter, `data` or `presentation`. Features without
   those folders (such as `home` and `reader`) keep their flat shape.

## Consequences

- `core` becomes the stable bottom layer again, and every I/O dependency of
  a feature or service can be replaced by a fake in tests.
- A tool can be read, changed and tested inside its own folder; adding a
  tool no longer touches `engine/tools`.
- More small interfaces and DI registrations. Accepted: they are the seams
  the tests use.
- The code moves in small PRs, tracked by
  [#42](https://github.com/mpannu03/velin/issues/42) (out of `core`) and
  [#43](https://github.com/mpannu03/velin/issues/43) (tool engines, one tool
  per PR). Until a move lands, the old location stays allowed.
- `test/architecture/architecture_test.dart` enforces each rule as its move
  lands ([#40](https://github.com/mpannu03/velin/issues/40)), with
  allow-lists that may only shrink. CONTRIBUTING's architecture section is
  updated in the same PRs.
