# Architecture decisions

Short records of decisions that shape Velin's code, so contributors can see
why things are the way they are. One file per decision, numbered in order
(`NNNN-short-title.md`), with three sections: **Context**, **Decision**,
**Consequences**.

A record is never rewritten once merged. To change a decision, add a new
record that supersedes the old one and set the old one's status to
`Superseded by NNNN`.

Propose a new record in a pull request; merging it accepts the decision.

| No. | Decision | Status |
| --- | --- | --- |
| [0001](0001-layer-architecture.md) | Layer architecture: contracts in core, features own their code | Accepted (amended by 0002) |
| [0002](0002-run-in-background-in-core.md) | `runInBackground` lives in `core` | Accepted |
| [0003](0003-ci-platform-jobs.md) | CI tests Windows and macOS when a change can affect them, and every night | Accepted (amended by 0007) |
| [0004](0004-settings-in-a-json-file.md) | Settings live in a versioned JSON file | Accepted |
| [0005](0005-releases-with-release-please.md) | release-please prepares releases, a person publishes them | Accepted |
| [0006](0006-no-web-app.md) | No web app; the web gets a website | Accepted |
| [0007](0007-no-platform-jobs-for-a-version-bump.md) | CI skips the platform jobs when only the version changes | Accepted |
