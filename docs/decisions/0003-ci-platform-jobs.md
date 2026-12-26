# 0003. CI tests Windows and macOS when a change can affect them

- Status: Accepted
- Date: 2026-12-26

## Context

Every pull request, and every merge to `main`, built the app and ran the
native engine and end-to-end tests on Linux, Windows and macOS: 11 to 13
minutes on Windows, 7 to 11 on macOS. GitHub's macOS runners are short of
capacity. Jobs wait for one, and GitHub cancels a job that waits 15 minutes,
which fails the pull request although nothing is wrong with it. The runs on
`main` compete with the open pull requests for the same runners.

Most changes are Dart code that is the same on every platform, already
covered by the unit, widget and golden tests in the Checks job.

## Decision

- **Pull requests** always run Checks. Linux runs unless only documentation
  changed. Windows and macOS run unless every changed file is documentation,
  a test, or Dart code in `lib/features`, `lib/shared` or `lib/l10n`. A
  tool's engine (`data/`) and `test/engine` use native libraries, so they
  run every platform. So does any path the list does not name.
- **`main` after a merge** runs Checks and Linux.
- **Every night**, before a release and when started by hand, everything
  runs.

Windows and macOS follow the same rule: neither is treated as the main
platform. Linux always runs because its runners are quick to get.

## Consequences

- Most pull requests no longer wait for a macOS runner.
- A break that only shows on Windows or macOS and comes from shared code is
  found the next night instead of in the pull request. It cannot reach a
  release, because Publish runs everything first.
- The required checks stay the same: GitHub counts a skipped job as passed.
  That needs fixed job names, so the platforms are separate jobs sharing the
  `platform-checks` action instead of a matrix.
