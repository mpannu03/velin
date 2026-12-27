# 0005. release-please prepares releases, a person publishes them

- Status: Accepted
- Date: 2026-12-27
- Issue: [#30](https://github.com/mpannu03/velin/issues/30)

## Context

The version, the tag and the release notes were made by hand, and nothing
connected them to what had been merged. `publish.yml` already built the
installers from a version tag. Pull requests are squash merged, so their
titles are the commits on `main`, and those already follow conventional
commits.

## Decision

- **release-please** runs on every push to `main` and keeps one release pull
  request open with the next version, `CHANGELOG.md` and the build number.
  It starts from the existing `v0.5.0`.
- **Merging that pull request** creates the tag and a *draft* release with
  the changelog. The tag starts `publish.yml`, which runs every check and
  adds the installers to the draft.
- **A person publishes the draft**, after trying an installer.
- Before 1.0.0 a breaking change raises the minor version. Going to 1.0.0 is
  a choice, made with a `Release-As: 1.0.0` footer.
- **A GitHub App** that is installed only on this repository provides the
  token. GitHub starts no workflows for what the built-in token creates, so
  the release pull request would miss its required checks and the tag its
  installers. A personal access token would work too, but belongs to a person
  and expires.
- **Pull request titles are checked**, because they now decide the version.

## Consequences

- The version in `pubspec.yaml` is never edited by hand.
- Only `feat`, `fix`, `perf`, `revert` and breaking changes appear in the
  changelog. Releases before 0.6.0 are described only on GitHub Releases.
- Without the app's credentials (`RELEASE_APP_CLIENT_ID` and
  `RELEASE_APP_PRIVATE_KEY`) no release pull request is made; everything
  else keeps working.
- A release waits for a macOS runner twice: for the release pull request
  and for the installers.
