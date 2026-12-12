# 0002. `runInBackground` lives in `core`

- Status: Accepted
- Date: 2026-12-12
- Issue: [#43](https://github.com/mpannu03/velin/issues/43)
- Amends: [0001](0001-layer-architecture.md) (the `engine` row: "background isolates")

## Context

ADR 0001 puts background isolates in `engine` and moves each PDF tool's
engine into its tool sub-feature (`sub_features/<tool>/data/`). It also
says features never import `engine`.

Four tool engines (compress, image to PDF, PDF to image, add watermark)
call `runInBackground`, a three-line wrapper around `Isolate.run` that keeps
the closure from capturing native handles. Once those engines move into
their features, they could no longer import it from `engine`.

## Decision

`runInBackground` moves to `lib/core/isolate/`. It is a pure function with
no state and no I/O of its own, using only `dart:isolate`, so it meets
rule 1 of ADR 0001 for `core`. `engine/rendering` and the tool
implementations import it from there.

The rule "features never import `engine`" stays as it is.

## Consequences

- A tool's `data/` folder can run CPU-heavy work off the UI isolate without
  an exception in the architecture test.
- `engine` keeps the document engine and page rendering; it no longer holds
  the isolate helper.
- Rejected alternatives: letting `data/` import `engine` (weakens rule 5 for
  one helper), and injecting a background-runner contract (wiring for a
  three-line function whose argument must be a top-level function anyway).
