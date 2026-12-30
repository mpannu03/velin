# Contributing to Velin

Thank you for your interest in contributing to Velin.

Velin is an open-source PDF application built with Flutter. Contributions are welcome, whether they are bug fixes, new features, improvements to the user experience, documentation, tests, or other improvements.

Before making a significant change, please consider opening an issue first to discuss the idea. This helps keep contributions aligned with the direction of the project.

## Getting Started

### Requirements

You will need:

* Flutter, at the version pinned in `.fvmrc`. CI and releases build with exactly that version, so using the same one locally avoids formatter and analyzer differences. The easiest way is [FVM](https://fvm.app/documentation/getting-started/installation), which installs and switches to the pinned version for you.
* A desktop development environment for your platform (Visual Studio on Windows, Xcode on macOS, or the GTK build tools on Linux; `flutter doctor` lists what is missing).

Clone the repository:

```
git clone https://github.com/mpannu03/velin.git
cd velin
```

Install the pinned Flutter version and check it:

```
fvm install
fvm flutter doctor
```

FVM links the SDK at `.fvm/flutter_sdk`. VS Code uses it through the committed `.vscode/settings.json` (which also formats and organizes imports on save); point other IDEs at that folder, and prefix the `flutter` and `dart` commands below with `fvm` (or put `.fvm/flutter_sdk/bin` first on your `PATH`). The git hooks use that SDK on their own. Without FVM, install exactly the version in `.fvmrc` and run the commands as written.

Install dependencies:

```
fvm flutter pub get
```

Turn on the repository's git hooks (once per clone):

```
git config core.hooksPath .githooks
```

* **pre-commit** refuses commits on `main`, scans the staged changes for secrets with [gitleaks](https://github.com/gitleaks/gitleaks#installing) (install it; without it the hook only warns) and refuses unformatted Dart files.
* **pre-push** refuses pushes to `main` and runs the fast checks: format, `flutter analyze` and bloc lint.

Never skip them with `--no-verify`; fix what they report.

Run the application:

```
flutter run
```

## Development

Before submitting a change, make sure the project builds and the relevant tests pass.

Run static analysis:

```
flutter analyze
```

The rules are [very_good_analysis](https://pub.dev/packages/very_good_analysis) plus the analyzer's strict modes (`strict-casts`, `strict-inference`, `strict-raw-types`), so implicit `dynamic` doesn't compile cleanly. The few rules turned off in `analysis_options.yaml` say why. Fix findings instead of adding `// ignore:`; when an ignore is truly needed, put the reason in a comment above it.

The bloc lint rules (`bloc_lint` in `analysis_options.yaml`) are not run by `flutter analyze` or the IDE; run them with the bloc CLI:

```
dart pub global activate bloc_tools 0.1.0-dev.25
dart pub global run bloc_tools:bloc lint .
```

Run tests:

```
flutter test --exclude-tags pdfium
```

Check the coverage floor (CI runs this too):

```
flutter test --exclude-tags pdfium --coverage
dart tool/check_coverage.dart
```

It fails when unit-test line coverage drops below `tool/coverage_floor.txt`. When your change raises coverage, raise the floor in the same pull request; never lower it.

Tests tagged `pdfium` load the real native PDF libraries. Run them with `flutter test --tags pdfium test/engine`; CI runs them on Windows, macOS and Linux (see [Continuous Integration](#continuous-integration) for when).

End-to-end tests in `integration_test/` launch the real app and drive it like a user (open a PDF, page and zoom, run a tool). They build the app first, so close any running Velin, then run them on your desktop:

```
flutter test integration_test -d windows   # or -d macos, -d linux
```

They keep all app data in a temporary folder and fake only the native file dialogs (see `integration_test/helpers/velin_app.dart`). CI runs them on every platform (see [Continuous Integration](#continuous-integration) for when). Group new ones by area, one file per area.

Check for copy-pasted code (needs Node.js; CI runs it too):

```
npx --yes jscpd@5.4.3
```

It fails when duplicated lines grow past the `threshold` in `.jscpd.json`. Extract a shared helper instead of copying; lower the threshold when you remove duplication.

Format the code:

```
dart format .
```

Please avoid committing generated files or unrelated formatting changes.

## Architecture

Velin follows a feature-oriented architecture with a clear separation between the application UI, core contracts, data access, services, and implementation details.

The target layers and the reasons for them are recorded in [ADR 0001](docs/decisions/0001-layer-architecture.md); this section describes the code as it is today and is updated as each move lands. Decisions that shape the code are kept in [docs/decisions](docs/decisions/README.md).

The main areas of the project are:

```
lib/
├── app/
├── core/
├── data/
├── engine/
├── features/
├── l10n/
├── platform/
├── services/
└── shared/
```

### `app`

Contains application-level concerns such as:

* Application configuration and the dependency-injection composition root (`app/di`)
* Routing and navigation
* The desktop shell and app commands
* Global application behavior

`app` is the only layer (with `main.dart`) that may import every other layer.

### `core`

Contains contracts and domain concepts that should not depend on concrete implementations.

Examples include:

* Document engine contracts
* Page selection
* Result handling
* Tasks
* File-related abstractions
* `runInBackground`, the helper that runs CPU-heavy work on a background isolate ([ADR 0002](docs/decisions/0002-run-in-background-in-core.md))

Core code should remain independent of UI and concrete implementation details wherever practical.

### `data`

Contains data access and persistence-related functionality.

This includes code responsible for storing, retrieving, and managing application data.

Data-layer implementations should remain separate from feature UI and should expose appropriate abstractions when consumed by other parts of the application.

### `engine`

Contains the shared PDF infrastructure: the document engine behind the reader and page rendering. It integrates the PDF libraries and implements contracts defined in `core`.

Each PDF tool's engine is not here: it lives in its tool sub-feature, as an interface in `domain/` and its implementation in `data/` (see `features` below).

PDF processing should remain separated from feature UI code.

### `platform`

Contains code that talks to the operating system: window placement, the open-files channel, the file picker, opening the file manager and log files on disk.

Like `engine` and `data`, it implements `core` contracts where other layers need it, and features never import it. Only `lib/app` and `lib/main.dart` use it directly.

### `services`

Contains application services that coordinate reusable application-level behavior which does not belong directly to a feature, data layer, or engine.

Services may coordinate multiple dependencies or provide functionality shared across different features.
They depend on `core` contracts, not on `data` or `engine` directly: for example `RecentDocumentService` renders thumbnails through the `PageImageRenderer` port, which `engine/rendering` implements.

Avoid putting feature-specific business logic into `services`.

### `features`

Contains user-facing application features.

Features generally contain their own:

* Page
* BLoC
* View
* ViewModel and Actions
* Widgets
* Layouts
* Models

The exact structure may vary depending on the feature, but feature code should remain cohesive and avoid unnecessary dependencies on unrelated features.

Pages generally own the feature-level BLoC, dependency injection, and orchestration required by that page.

Views compose layouts and feature UI, while widgets should remain as dumb and reusable as practical.

A feature that owns logic beyond its UI splits into layers ([ADR 0001](docs/decisions/0001-layer-architecture.md), rule 6). All tools sub-features have this shape; `merge_pdf` is the template:

```
merge_pdf/
├── domain/        # input model and `abstract interface class MergePdfEngine`; no Flutter
├── data/          # `PdfMergePdfEngine`, the pdfrx implementation
├── presentation/  # bloc, view, layout and widgets
└── merge_pdf.dart # barrel: domain and presentation
```

`lib/app/di` registers the `data` implementation against the `domain` interface, so the cubit only knows the interface and its tests mock it. The engine's native test (tagged `pdfium`) sits next to the implementation under `test/.../data/`.

#### ViewModel and Actions

A page hands its view two objects, and the view takes nothing else ([#44](https://github.com/mpannu03/velin/issues/44)):

* `x_view_model.dart`: **data only**, extends `Equatable`, built by a pure `XViewModel.fromState(state)` factory (no `BuildContext`, no cubit). Unit-test `fromState`.
* `x_actions.dart`: **callbacks only**, created once per page, e.g. `XActions.of(cubit, onBack: context.pop)`. A tool's actions extend `ToolActions`, which also carries the running task's `ToolTaskHandle`: progress ticks too often to live in the state or the ViewModel.

Tool pages wire this with `ToolBlocPage` (`lib/features/tools/view/`): it provides the cubit, creates the actions once and rebuilds the view only when the ViewModel changes. Pages that switch on their state (reader, document workspace) or listen for navigation (home) create the actions once in a small `State` and build the ViewModel from the state they show. A widget the page keeps across rebuilds, such as the workspace's document viewer, is passed to the view as its own argument, not in the ViewModel; `test/architecture/view_signature_test.dart` checks that views take only `viewModel` and `actions` (the document viewer is its one allow-listed extra) and that ViewModels hold no callbacks. View and layout tests build a ViewModel by hand and pass fake actions; no bloc needed.

### `l10n`

Contains localization resources and generated localization code.

User-facing strings should be defined through the project's ARB localization files rather than hard-coded throughout the UI.

### `shared`

Contains reusable UI components, the theme and design tokens (`shared/theme`), app effects such as snackbars and confirmations (`shared/effects`), extensions, and utilities that are appropriate for use across multiple features.

Avoid placing feature-specific code in `shared`.

### Enforced rules

`test/architecture/architecture_test.dart` checks these on every test run. It parses the code with `package:analyzer`, so formatting and conditional imports cannot hide an import.

* **Layers import downwards only** ([ADR 0001](docs/decisions/0001-layer-architecture.md)). `core` imports only `core`; `engine`, `data`, `platform` and `services` import only themselves and `core`; `shared` imports `core` and `l10n`; `features` import `core`, `shared`, `services` and `l10n`, never `engine`, `data` or `platform`.
* **Features use each other only through their public barrel**, `lib/features/<name>/<name>.dart`, never another feature's internals.
* **Widgets, layouts and views are dumb.** Files under a feature's `widgets/` and `layout/`, and `*_view.dart` files, never import a bloc, `flutter_bloc` or get_it; they get data and callbacks through constructor arguments or their ViewModel. Pages (`*_page.dart`) connect to blocs.
* **get_it only where things are wired**: pages, `lib/app` and `lib/main.dart`.
* **Files stay short**: at most 300 lines for UI (`widgets/`, `view/`, `layout/`, `shell/`, `navigation/`) and 400 for everything else. Split the file when it grows.
* **Feature shape.** Each feature (and each tools sub-feature) has its barrel and only the folders `bloc`, `layout`, `models`, `registry`, `sub_features`, `view`, `widgets`, plus `domain`, `data` and `presentation`. A feature with `domain/` or `data/` keeps `bloc`, `layout`, `view` and `widgets` under `presentation/` and nowhere else; a feature without them has no `presentation/`.
* **Feature layers.** Inside a feature, `domain` imports no Flutter (`package:flutter*`, `material_ui`), `data` or `presentation`, and `presentation` never imports `data`.

`test/architecture/hard_coded_text_test.dart` fails on string literals with words in `Text(...)`, `SelectableText(...)` and text arguments such as `hintText`, `labelText`, `tooltip`, `message` and `semanticLabel`, also when they are the fallback of a `??` or a branch of a `? :`. Put the text in `lib/l10n/app_en.arb` instead.

`test/architecture/dependencies_test.dart` fails when a package in `pubspec.yaml` is not imported anywhere, or is listed under `dependencies` but only used by tests or tools. Packages needed without an import, such as command-line tools, are listed there with a reason.

`test/architecture/theme_tokens_test.dart` also fails on hard-coded styling outside `lib/shared/theme`: colour literals (`Color(0x…)`, `Colors.*` except `transparent`), numbers in `EdgeInsets`, `SizedBox` gaps and `BorderRadius.circular`, `fontSize:` numbers and raw `TextStyle(`. Use `AppSpacing`, `AppRadius`, `AppColors` and the theme instead. Deliberate exceptions (such as the Windows close-button red) are listed with a reason.

Existing violations are listed in allow-lists at the top of those tests. The lists may only shrink: when you fix an entry, the test fails until you remove it. Never add to them to make a change pass; fix the code instead.

## State Management

Velin uses BLoC for feature-level state management.

Prefer:

* Explicit events and states
* Sealed classes where appropriate
* Small, focused BLoCs
* Immutable state
* Manual `copyWith` implementations where needed
* Value equality through [`equatable`](https://pub.dev/packages/equatable): states, ViewModels and value types extend `Equatable` (or mix it in with `with Equatable` when they already extend a class) and list their fields in `props`. Don't hand-write `operator ==` and `hashCode`.

Avoid introducing another state-management framework unless there is a strong architectural reason and the change has been discussed beforehand.

## Dependency Injection

Velin uses `get_it` for dependency injection.

Dependencies are registered in the composition root, `lib/app/di`, rather than instantiated directly throughout the UI. Pages read them from the `getIt` locator in `lib/core/di/injection.dart`.

Pages are responsible for creating the feature-level orchestration needed by that page, while reusable services, data components, and engines should be provided through dependency injection.

## Result Handling

Velin uses the `Result` abstraction for operations that can succeed or fail.

When an operation crosses a layer or represents an expected failure case, prefer returning a `Result` rather than allowing exceptions to propagate through feature boundaries.

Follow the existing `core/result` implementation and conventions when adding new operations.

### Failure codes

Every `AppFailure` has a stable UPPER_SNAKE `code`. It appears in logs and in
`toString()`, so a bug report can name the exact failure. Codes are not
user-facing text: the UI picks a localized message with a `switch` over the
sealed type. Never rename or reuse a code. When you add a failure, give it a new
code, list it here, and add it to `test/core/error/app_failure_test.dart`.

| Code | Failure | Meaning |
| --- | --- | --- |
| `FILE_NOT_FOUND` | `FileNotFoundFailure` | The file or folder does not exist. |
| `FILE_ACCESS_DENIED` | `FileAccessDeniedFailure` | The OS refused access to the file. |
| `FILE_IN_USE` | `FileInUseFailure` | Another program has the file locked. |
| `DISK_FULL` | `DiskFullFailure` | No space left to write. |
| `FILE_SYSTEM_ERROR` | `FileSystemFailure` | Any other file system error. |
| `OUTPUT_SAME_AS_INPUT` | `OutputSameAsInputFailure` | The output path would overwrite an input. |
| `UNSUPPORTED_FILE_TYPE` | `UnsupportedFileTypeFailure` | The file is not a type Velin opens. |
| `PASSWORD_REQUIRED` | `PasswordRequiredFailure` | The document is encrypted and needs a password. |
| `WRONG_PASSWORD` | `WrongPasswordFailure` | The password given is incorrect. |
| `CORRUPT_DOCUMENT` | `CorruptDocumentFailure` | The document is damaged or not valid. |
| `UNSUPPORTED_DOCUMENT_FEATURE` | `UnsupportedDocumentFeatureFailure` | The document uses a feature Velin cannot handle. |
| `DOCUMENT_NOT_ENCRYPTED` | `DocumentNotEncryptedFailure` | Decryption was asked for an unencrypted document. |
| `INVALID_IMAGE` | `InvalidImageFailure` | An image input could not be decoded. |
| `INVALID_PAGE_SELECTION` | `InvalidPageSelectionFailure` | A page range typed by the user is not valid. |
| `NETWORK_ERROR` | `NetworkFailure` | No connection, or the request timed out. |
| `SERVER_ERROR` | `ServerFailure` | A remote service answered with an error status. |
| `DICTIONARY_ENTRY_NOT_FOUND` | `DictionaryEntryNotFoundFailure` | The dictionary has no entry for the word. |
| `CANCELLED` | `CancelledFailure` | The user cancelled; nothing is shown. |
| `UNEXPECTED` | `UnexpectedFailure` | A bug; logged as SEVERE with its stack trace. |

## PDF and Document Processing

PDF functionality is intentionally separated from the UI.

Features should depend on the appropriate core contract rather than directly coupling application UI to a concrete PDF implementation whenever a contract already exists.

Concrete PDF processing implementations belong under `engine/` when several features share them, and under the tool's own `data/` folder when one tool uses them.

This separation allows PDF libraries and implementations to evolve without requiring the feature layer to know their internal details.

## UI Guidelines

Velin is designed as a responsive application with desktop and mobile as first-class platforms.

When contributing UI:

* Design for both desktop and mobile experiences.
* Prefer existing Velin widgets and components where available.
* Follow the existing Material 3 design system.
* Keep the interface clean, practical, and consistent across platforms.
* Follow the existing responsive layout patterns.
* Consider platform-appropriate interaction patterns, including mouse, keyboard, touch, and gestures.
* Ensure interactive controls have appropriate tooltips, labels, or accessible alternatives.
* Use appropriate touch targets and spacing on smaller screens.
* Avoid unnecessary visual decoration.
* Avoid introducing platform-specific behavior unless it is necessary for a better platform experience.

When a reusable UI pattern appears more than once, consider whether it belongs in `shared/`.

## Localization

User-facing strings should be localized.

Do not hard-code user-visible application text directly in widgets when the text belongs to the application UI.

Add new strings to the appropriate ARB localization files and use the generated localization classes through the existing localization setup.

## Testing

New functionality should include appropriate tests.

Depending on the change, this may include:

* Unit tests for core logic
* BLoC tests for feature state transitions
* Widget tests for UI behavior
* Regression tests for fixed bugs

Tests should focus on behavior rather than implementation details.

When fixing a bug, a regression test is encouraged whenever practical.

### Golden tests

Golden (screenshot) tests catch visual regressions in each screen. They use
[alchemist](https://pub.dev/packages/alchemist) and draw a page's
`*_view.dart` from a hand-built ViewModel and fake Actions: no bloc, no
mocks.

* Write them with `viewGoldenTest` from `test/helpers/golden.dart`, in
  `<view>_golden_test.dart` next to the view's other tests. One call draws
  a view state in light and dark, at text scale 1.0 and 1.5, in a desktop
  window.
* Keep inputs fixed: no `DateTime.now()` (use dates older than five weeks,
  which show as a date), no real files.
* Only the CI goldens (`goldens/ci/`) are committed. They draw text as
  blocks, so they match on Windows, macOS and Linux. `--update-goldens`
  also draws readable `goldens/<platform>/` images on your machine to look
  at; git ignores them and normal test runs don't compare them.
* CI goldens pass when up to 0.02% of pixels differ (`_ciDiffThreshold` in
  `test/flutter_test_config.dart`): operating systems round fractional text
  widths differently, leaving 1px slivers. Anything visible changes far
  more and still fails. Don't raise it to make a test pass.
  A view that measurably needs more passes `ciDiffThreshold` to
  `viewGoldenTest`, with the measured reason next to it (today the
  document workspace, whose centred toolbar shifts 1px between systems, and
  Merge PDF, whose many centred page numbers each leave a sliver).
* After an intended visual change, update them deliberately with
  `flutter test --tags golden --update-goldens` and commit the new images;
  reviewers check the image diff in the pull request.
* When a golden fails, its `failures/` folder (git-ignored) holds the
  expected, actual and difference images. In CI, download the
  `golden-failures` artifact from the run.

### README images

The README's screenshots are drawn from the app's own widgets with invented
documents, not captured by hand. After a visible UI change, redraw them on
Windows (they use its fonts) and commit the new images:

```sh
fvm flutter test --tags screenshots --run-skipped
```

## Code Style

Follow the existing Dart and Flutter conventions used throughout the repository.

In particular:

* Run `dart format .` before committing.
* Keep imports organized and consistent with the existing codebase.
* Prefer small, focused classes and methods.
* Avoid unnecessary abstractions.
* Avoid introducing dependencies without a clear benefit.
* Keep public APIs intentional and minimal.
* Prefer readable code over clever code.

Velin intentionally avoids unnecessary code generation and abstraction layers. New dependencies or architectural patterns should have a clear reason to exist.

## Continuous Integration

Every pull request runs the `CI` workflow. How much of it depends on what changed ([ADR 0003](docs/decisions/0003-ci-platform-jobs.md), [ADR 0007](docs/decisions/0007-no-platform-jobs-for-a-version-bump.md)):

* **Checks**, always: formatting, `flutter analyze`, `bloc lint` and the unit and widget tests.
* **Linux**, unless only documentation or the version number changed, as in a release pull request: a debug build of the app, the `pdfium` engine tests against the native libraries, and the end-to-end tests.
* **Windows** and **macOS**: the same as Linux, when the change could behave differently there. They are skipped when it only touches `lib/features`, `lib/shared`, `lib/l10n`, tests or documentation, except a tool's `data/` engine and `test/engine`.

A skipped job counts as passed; all the others must pass before a pull request can be merged. The branch does not have to be up to date with `main`: Checks and Linux run again on `main` after every merge and report a break there. Every platform is tested on `main` each night and before the installers of a release are built. To run everything on a branch, start the `CI` workflow by hand from the Actions tab.

## Pull Requests

Before opening a pull request:

1. Make sure your branch is based on the current `main` branch.
2. Run `dart format .`.
3. Run `flutter analyze` and `bloc lint` (see Development).
4. Run `flutter test --exclude-tags pdfium`.
5. Verify the application manually when the change affects UI or runtime behavior.
6. Keep the pull request focused on one logical change.

A good pull request should explain:

* What changed
* Why the change was needed
* How it was implemented
* How it was tested

For UI changes, screenshots or screen recordings are appreciated.

Please avoid combining unrelated refactoring, formatting changes, or feature work into the same pull request.

## Commit Messages

Pull requests are squash merged, so **the pull request title becomes the commit on `main`**. It must be a [conventional commit](https://www.conventionalcommits.org), and the `PR title` check enforces it: the next version and the changelog are made from these titles.

```
feat(reader): add bookmarks
fix(merge): keep the page order of rotated files
feat(settings)!: drop the old settings file
```

| Title starts with | Next version, from 0.5.0 | In the changelog |
| --- | --- | --- |
| `fix`, `perf` | 0.5.1 | yes |
| `feat` | 0.6.0 | yes |
| any type with `!` (breaking) | 0.6.0 (1.0.0 is chosen by hand) | yes |
| `refactor`, `test`, `docs`, `chore`, `ci`, `build` | no release by themselves | no |

Write `feat` and `fix` titles for the people who use Velin: they read them in the release notes. Commits inside a pull request can be worded freely.

## Releases

Never edit the version in `pubspec.yaml` by hand. [release-please](https://github.com/googleapis/release-please) does it ([ADR 0005](docs/decisions/0005-releases-with-release-please.md)):

1. After each merge it updates one pull request, `chore(main): release x.y.z`, with the next version and its changelog. Leave it open until you want to release.
2. Merging it creates the tag and a draft GitHub release. `publish.yml` then runs every check and adds the installers to the draft.
3. Download an installer from the draft, try it, add highlights to the notes if you like, and publish the draft.

If the installers fail to build for a passing reason (such as no free macOS runner), rerun the failed jobs of the `Publish` run. If the release itself is broken, leave the draft unpublished and merge a `fix`; the next version replaces it.

## Reporting Bugs

Use the appropriate GitHub issue template when reporting a bug.

Please include:

* Velin version
* Operating system
* Steps to reproduce
* Expected behavior
* Actual behavior
* Relevant logs or screenshots

The more information provided, the easier it is to reproduce and fix the problem.

## Feature Requests

Feature ideas and improvements are welcome.

Before implementing a significant new feature, open an issue to discuss:

* The problem being solved
* The proposed behavior
* Why the feature would be useful
* Any relevant design or technical considerations

This helps avoid spending time implementing something that may not fit Velin's direction.

## Documentation

Documentation improvements are welcome.

If you find something that is missing, incorrect, or unclear, please open a documentation issue or submit a pull request with the proposed improvement.

Where the project is heading is in [docs/ROADMAP.md](docs/ROADMAP.md).

## Code of Conduct

By participating in the Velin project, you agree to follow the project's [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

Please do not report security vulnerabilities through public GitHub issues.

See the [Security Policy](SECURITY.md) for information about reporting security vulnerabilities privately.

## License

By contributing to Velin, you agree that your contributions will be licensed under the project's existing license.

See the [LICENSE](LICENSE) file for the complete license terms.

Thank you for contributing to Velin!
