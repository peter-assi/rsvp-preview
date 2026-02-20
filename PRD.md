# RSVP Preview Reader - Local Product Requirements Document

## 1. Summary

Build a local-only macOS companion app that provides RSVP (Rapid Serial Visual Presentation) reading for content shown in Apple Preview.

Primary use:
- Read selected text from the currently focused Preview window.
- Read full document text from the active Preview PDF.

This is explicitly for local use and direct distribution (no App Store requirements).

## 2. Goals

- Support two reading modes:
- `Selection`: read currently selected text in Preview.
- `Document`: read the full active document text.
- Preserve reading behavior parity with existing Chrome extension logic:
- Tokenization and whitespace normalization.
- Chunking (`1-6` words).
- Pivot-letter highlighting.
- Delay logic based on WPM + punctuation/word-length slowdown.
- Provide low-friction controls:
- Global hotkeys for start/pause/resume/stop.
- Small movable controller for WPM/chunk/mode.
- Persist settings and controller position between runs.

## 3. Non-goals (MVP)

- No cloud sync.
- No App Store packaging.
- No browser extension support in this repo.
- No multi-user profile support.
- No advanced PDF annotations or editing.

## 4. User Stories

- As a user, I can select text in Preview and start RSVP reading from a hotkey.
- As a user, I can switch to document mode and read all text in the active PDF.
- As a user, I can pause/resume/stop quickly without changing apps.
- As a user, I can tune WPM/chunk size and have those settings remembered.
- As a user, I get clear errors when text extraction fails or permissions are missing.

## 5. Functional Requirements

### FR-1 Selection Mode
- Try Accessibility (`AXSelectedText`) from frontmost Preview UI element.
- If unavailable/empty, optionally use copy fallback (`Cmd+C` -> pasteboard read -> restore clipboard).
- Normalize and enqueue text for RSVP playback.

### FR-2 Document Mode
- Resolve active Preview document path.
- Open file with `PDFKit` and extract all text.
- If a page has no text and OCR is enabled, run `Vision` OCR fallback per page image.
- Concatenate pages with sensible spacing and feed to RSVP engine.

### FR-3 Playback UX
- Overlay window with centered anchor panel and pivot-highlighted word/chunk.
- Controls:
- Start
- Pause/Resume
- Stop
- WPM (`60-1200`)
- Chunk size (`1-6`)
- Mode (`Selection` / `Document`)
- Progress indicator (`index / total`).

### FR-4 Hotkeys
- Configurable defaults:
- Start or toggle: `Cmd+Shift+Y`
- Stop: `Esc` while overlay is active
- Optional explicit selection start: `Cmd+Shift+S`
- Hotkeys must work while Preview is focused.

### FR-5 Persistence
- Persist settings (mode, WPM, chunk size, OCR enabled flag).
- Persist controller location and visibility preference.

### FR-6 Permission + Error Handling
- First-run permission checks and actionable prompts.
- Toast/banner errors:
- No selection text found.
- No active Preview document found.
- PDF extraction/OCR failed.

## 6. Quality Requirements

- Startup-to-first-word latency:
- Selection mode: <= 300 ms target.
- Document mode (text PDF): <= 1.5 s for medium files (~100 pages).
- Stable playback cadence with bounded timer drift.
- No crash on permission denial, empty documents, or very large PDFs.

## 7. Architecture

- `AppShell` (SwiftUI/AppKit): lifecycle, menus, settings.
- `ReaderCore` (Swift): tokenize/chunk/pivot/delay engine.
- `CaptureService`:
- `AXCaptureProvider` for selected text + active document metadata.
- `CopyFallbackProvider` for selection capture fallback.
- `PDFService`:
- `PDFTextExtractor` (PDFKit).
- `PDFOCRExtractor` (Vision, optional per page).
- `PlaybackEngine`: state machine + scheduler for running/paused/stopped.
- `OverlayUI`: always-on-top window + controller.
- `HotkeyService`: global shortcut registration and dispatch.
- `SettingsStore`: persisted preferences.

## 8. Risk Register

- Accessibility APIs may not expose expected Preview metadata on all versions.
- Mitigation: layered fallback path + explicit failure messaging.
- Copy fallback may interfere with clipboard content.
- Mitigation: snapshot and restore pasteboard safely.
- OCR can be slow on scanned PDFs.
- Mitigation: default OCR off, progress indicator, page/time budget.
- Large documents can create memory pressure.
- Mitigation: lazy chunk generation or page-batched tokenization (if needed).

## 9. Milestones

### M1 Foundation + Engine Parity
- App scaffold, hotkey skeleton, ReaderCore port + unit tests.

### M2 Selection Pipeline
- Accessibility capture + copy fallback + start/stop loop working.

### M3 Document Pipeline
- Active file path resolution + PDFKit extraction + document mode flow.

### M4 UX + Polish
- Overlay/controller polish, persistence, permission UX, error states.

### M5 Hardening
- Manual regression checklist, stress checks with large/scanned PDFs, release scripts.

## 10. Acceptance Criteria (MVP)

- With Preview frontmost and text selected, hotkey starts reading selection.
- With document mode selected, hotkey reads full document text from active PDF.
- Pause/resume/stop are reliable and visible in UI state.
- WPM/chunk/mode persist after app restart.
- Missing permissions and extraction failures are surfaced with clear guidance.
