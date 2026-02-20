# RSVP Preview Reader

Local macOS companion app for RSVP reading from Apple Preview.

## Status

Initial implementation is in progress with:
- Swift package scaffold (`app` + `core` + tests)
- ReaderCore parity port from the Chrome extension
- Selection/document capture services (AX + copy fallback + PDFKit + OCR)
- Overlay playback window, controller UI, and global hotkeys
- Hotkeys scoped to Preview frontmost (`Space`, `Esc`, `Cmd+Shift+Y`, `Cmd+Shift+S`)

## Quickstart

```bash
./scripts/build.sh
./scripts/test.sh
./scripts/run.sh
./scripts/generate-icon.sh
./scripts/package.sh
```

## Planning docs

- PRD: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/PRD.md`
- Ticket backlog: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/TICKETS.md`
- Codex chunk plan: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/CODEX_EXECUTION_PLAN.md`
- QA checklist: `/Users/peter.assi/Projects/mentimeter/codex/rsvp-preview/docs/QA.md`
