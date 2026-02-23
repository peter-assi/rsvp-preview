# QA Checklist

## Preconditions

- macOS app is built and launches.
- Accessibility permission can be toggled in System Settings.
- Test PDFs available:
  - text-based short PDF
  - text-based large PDF (100+ pages)
  - scanned/image PDF

## Selection mode checks

- With Preview frontmost and text selected, `Cmd+Shift+Y` starts reading.
- With Preview frontmost and text selected, `Space` also toggles start/pause/resume.
- `Cmd+Shift+Y` pauses and resumes.
- Outside Preview, hotkeys do not trigger and do not consume key presses.
- When switching away from Preview mid-playback, reading auto-pauses and overlay hides.
- Returning to Preview shows paused state; `Space` resumes.
- `Esc` stops playback when overlay is active.
- With no selection, user sees a clear error.

## Document mode checks

- Document mode starts from active Preview document.
- Progress and WPM labels update while reading.
- Text-based PDFs extract quickly.
- Empty/invalid document paths show actionable errors.

## OCR checks

- With OCR disabled, scanned PDF reports no readable text.
- With OCR enabled, scanned PDF returns readable text on at least first pages.
- OCR does not crash on large scanned PDF.

## Permission and fallback checks

- Without Accessibility permission, app shows guidance.
- "Open Accessibility Settings" action opens the expected settings pane.
- Copy fallback restores clipboard content after capture.

## Persistence checks

- WPM/chunk/mode/OCR settings persist across relaunch.

## Smoke regression checks

- App builds with `./scripts/build.sh`.
- Tests pass with `./scripts/test.sh`.
- Packaging succeeds with `./scripts/package.sh`.
