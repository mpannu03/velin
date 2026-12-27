# 0006. No web app; the web gets a website

- Status: Accepted
- Date: 2026-12-27

## Context

Flutter can build for the web, and the repository still had the `web/` folder
from the project template. Velin was never built or tested there.

The main packages (pdfrx, drift, pdf_manipulator) do support the web, but
each brings a WebAssembly engine. PDFium alone is about 5 MB before
compression, on top of Flutter's own engine. 66 of 489 Dart files use
`dart:io`, which browsers do not have; 49 of them are in the PDF tools.

A browser also limits what Velin is for: reopening files where you stopped,
"Open with", and working on files that stay on your computer.

## Decision

- Velin ships on Windows, macOS and Linux, with iOS and Android next. There
  is no web app, and the `web/` folder is removed.
- The web gets a website instead: what Velin does, screenshots and downloads.
  It will be a static site (Astro on GitHub Pages), separate from the app.

## Consequences

- Code may use `dart:io` and native libraries without a web fallback.
- If many people ask for the web, start with a small demo of one or two tools
  and record it in a new decision.
- `flutter create --platforms=web .` brings the folder back.
