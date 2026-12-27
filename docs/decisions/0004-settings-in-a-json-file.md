# 0004. Settings live in a versioned JSON file

- Status: Accepted
- Date: 2026-12-27
- Issue: [#126](https://github.com/mpannu03/velin/issues/126)

## Context

Velin gets its first user settings, and more will follow. They need a place
to live that is cheap to extend: users update from any older version, and
some go back to one.

The theme must be known before the first frame, or a dark-theme user sees a
white flash at every start. The drift database holds the recent documents,
is opened lazily, and has never had a migration.

## Decision

Settings are stored in `settings.json` in the app-support folder, next to
`window.json`. `SettingsRepository` in `core/settings` is the contract and
`FileSettingsRepository` in `data/settings` the implementation, loaded in
`main.dart` before the app is drawn.

- **A new setting** adds a field with a default. A missing key means the
  default, so `version` does not change and nothing is migrated.
- **A renamed key or a changed meaning** raises `version` and adds one
  tested step that upgrades older files. There is no step yet, so there is
  no code for them yet.
- **An invalid value** falls back to that setting's default only. A file
  that cannot be read at all gives all defaults; Velin always starts.
- **Keys and values this version does not know** are kept when it saves, so
  trying an older version does not lose a newer one's settings.
- Values are stored by enum name. Those names are never renamed.

Data that is queried or grows (recent documents, later annotations) belongs
in the database, not here.

## Consequences

- Adding a setting touches the model, its JSON and the page, and needs no
  code generation or migration.
- The recent documents are not put at risk by a schema change made only for
  settings.
- Nothing but Velin's own code checks the file's structure, so every rule
  above has a test.
