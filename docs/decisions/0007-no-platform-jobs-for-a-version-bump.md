# 0007. CI skips the platform jobs when only the version changes

- Status: Accepted
- Date: 2026-12-30

Amends [0003](0003-ci-platform-jobs.md).

## Context

release-please keeps a release pull request open and updates it as changes
land on `main` ([0005](0005-releases-with-release-please.md)). It changes
`CHANGELOG.md`, `.release-please-manifest.json` and the version in
`pubspec.yaml`. The last two were not on the list in 0003, so each update
built and tested the app on Linux, Windows and macOS: about 32 minutes of
runner time, including a scarce macOS runner, for code already tested.

## Decision

- `.release-please-manifest.json` counts as documentation.
- `pubspec.yaml` counts as documentation when the `version:` line is the only
  thing that changed. Any other change to it runs every platform.
- The rule looks at what changed, not at who opened the pull request.

## Consequences

- A release pull request runs only the Checks job. The skipped jobs count as
  passed, so it can still be merged.
- A release is still tested everywhere: Publish runs everything before it
  builds the installers.
