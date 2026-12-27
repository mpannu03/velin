# AGENTS.md

Rules for anyone changing Velin, human or AI agent. [CONTRIBUTING.md](CONTRIBUTING.md)
has the full setup, architecture and conventions. This file is the short list
you must not break.

## Project

Velin is an open-source, all-in-one PDF app in Flutter (BLoC, get_it, pdfrx,
drift). It ships on Windows, macOS and Linux equally; iOS and Android are
planned. Never treat one desktop platform as "the" platform.

Keep it light: binary size and memory are features. Don't add heavy
dependencies or icon fonts without a reason that's been discussed first.

## Architecture (enforced by `test/architecture/`)

- Target layers and why: `docs/decisions/0001-layer-architecture.md`. New
  code follows it; record new decisions as ADRs in `docs/decisions/`.
- Layers import downwards only (ADR 0001): `app` / `main.dart` →
  `features` → `shared`, `services` → `core`. `data`, `engine` and
  `platform` implement `core` contracts; features never import them.
  `core` imports nothing else.
- Dependency wiring lives only in `lib/app/di`; get_it is read only there,
  in `lib/main.dart` and in pages (`*_page.dart`).
- Features use each other only through `lib/features/<name>/<name>.dart`.
- A `*_view.dart` takes only `viewModel` (Equatable data, no callbacks)
  and `actions` (callbacks).
- Feature `widgets/`, `layout/` and `*_view.dart` are dumb: no bloc,
  `flutter_bloc` or get_it imports.
- No hard-coded user-facing text in `Text(...)`, `hintText`, `tooltip` and
  similar; use `lib/l10n/app_en.arb`.
- At most 300 lines per UI file, 400 for other files.
- Allow-lists in that test may only shrink. When a check fails, fix the code,
  never the check.

## Code

- Style only through `shared/theme` tokens and shared widgets; no ad-hoc
  colours, paddings, gaps, radii or font sizes
  (`test/architecture/theme_tokens_test.dart` enforces it).
- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`.
- All user-facing text goes in `lib/l10n/app_en.arb`.
- Expected failures cross layers as `Result` / `AppFailure`, not exceptions.
  Each failure has a stable UPPER_SNAKE `code`; never rename or reuse one,
  and list new codes in CONTRIBUTING.md.
- Value equality (states, ViewModels, value types) through `equatable`
  `props`; never hand-written `operator ==` / `hashCode`.
- Every source file with logic gets a test next to its mirror path under
  `test/`, in the same commit.
- No copy-paste: extract a shared helper. jscpd fails CI when duplication
  grows.
- Lints are very_good_analysis + strict analyzer modes. Fix findings; an
  `// ignore:` needs a comment saying why.
- Unit-test coverage may not drop below `tool/coverage_floor.txt`
  (`dart tool/check_coverage.dart` after `flutter test --coverage`);
  raise the floor when coverage rises, never lower it. CI also scans for
  secrets (gitleaks) and vulnerable dependencies (OSV-Scanner).
- Views have golden tests (`viewGoldenTest`, CONTRIBUTING.md "Golden
  tests"). After an intended visual change, run
  `flutter test --tags golden --update-goldens` and commit the images.

## Checks before you push

Flutter is pinned in `.fvmrc`: use FVM (`fvm install`, then `fvm flutter` /
`fvm dart`, or `.fvm/flutter_sdk/bin` first on `PATH`). Bump the version
there, never only in CI.

```
dart format .
flutter analyze
dart pub global run bloc_tools:bloc lint .
npx --yes jscpd@5.4.3
flutter test --exclude-tags pdfium <touched test files>
```

`flutter analyze` and the IDE miss the bloc lint rules, so run the bloc CLI.
While iterating, run only the tests for the files you touched; run the full
suite (about 10 minutes, memory-hungry) once before opening a PR; a PR
that changes no code under `lib/` can rely on CI for it. CI runs the
checks and unit tests on every PR, and the builds, native engine tests and
end-to-end tests on the platforms a change can affect (ADR 0003); every
night and before a release it runs everything. Run the end-to-end tests in
`integration_test/` with `flutter test integration_test -d <platform>`
(close a running Velin first). End-to-end tests never touch real user data: use the helpers in
`integration_test/helpers/`.

## Git

- Never commit to `main`; branch and open a pull request. `main` is protected
  and accepts squash merges only, so the PR title becomes the commit:
  use conventional commits (`feat(reader): ...`, `fix`, `refactor`, `test`,
  `docs`, `chore`, `ci`). The title decides the next version and is a line in
  the release notes. Never edit the version in `pubspec.yaml` or
  `CHANGELOG.md` by hand; release-please does (ADR 0005).
- Small logical commits inside a PR; one cohesive change per PR.
- Never bypass hooks (`--no-verify`). Enable them once per clone with
  `git config core.hooksPath .githooks`: pre-commit refuses commits on main
  and runs gitleaks + format; pre-push refuses pushes to main and runs
  format, analyze and bloc lint.
- Never commit secrets.
