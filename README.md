# RSVP Preview Reader

Local macOS companion app for RSVP reading from Apple Preview.

## Status

Initial implementation is in progress with:
- Swift package scaffold (`app` + `core` + tests)
- ReaderCore parity port from the Chrome extension
- Selection/document capture services (AX + copy fallback + PDFKit + OCR)
- Overlay playback window, controller UI, and global hotkeys
- `Space`/`Esc` handled via non-consuming key monitor in Preview context only
- Playback auto-pauses and overlay hides when Preview loses focus

## Quickstart

```bash
./scripts/build.sh
./scripts/test.sh
./scripts/run.sh
./scripts/generate-icon.sh
./scripts/package.sh
```

`./scripts/run.sh` performs a clean restart by terminating prior `rsvp-preview-reader` instances first.
`./scripts/build.sh` now also refreshes `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/dist/RSVPPreviewReader.app` so launching the app bundle uses the latest code.

## Planning docs

- PRD: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/PRD.md`
- Ticket backlog: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/TICKETS.md`
- Codex chunk plan: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/CODEX_EXECUTION_PLAN.md`
- QA checklist: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/QA.md`
