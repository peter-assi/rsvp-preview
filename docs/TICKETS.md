# RSVP Preview Reader - Implementation Tickets

## How this backlog is structured

- Tickets are ordered for execution.
- Each ticket is scoped to a single mergeable chunk.
- Tickets marked `parallel` can run concurrently after dependencies are met.
- Estimates are rough engineering effort for one contributor in Codex.

## Current status

- Completed: `T-001`, `T-002`, `T-003`, `T-004`, `T-005`, `T-007`, `T-008`, `T-010`
- Implemented baseline, needs manual validation/polish: `T-006`, `T-009`, `T-011`, `T-012`

## Chunk A: Foundation

### T-001 Project scaffold and developer workflow
- Type: `setup`
- Estimate: `0.5-1 day`
- Dependencies: none
- Scope:
- Create Swift project structure (app target + test target).
- Add formatting/lint script and standard build/test scripts.
- Add repo docs for run/build/test commands.
- Deliverables:
- Buildable macOS app skeleton.
- `README.md` with bootstrap commands.
- DoD:
- Fresh clone builds locally with one command.
- Unit tests run with one command.

### T-002 ReaderCore parity port from JS to Swift
- Type: `core`
- Estimate: `1 day`
- Dependencies: T-001
- Scope:
- Implement Swift equivalents of:
- `normalizeText`
- `tokenizeWords`
- `createChunks`
- `getPivotIndex`
- `formatChunkHtml` (or attributed-string equivalent)
- `calculateDelayMs`
- Mirror extension unit tests behavior.
- Deliverables:
- `ReaderCore.swift`
- Unit tests validating parity with existing JS logic.
- DoD:
- All ReaderCore tests pass.
- Delay and pivot thresholds match extension behavior.

## Chunk B: Capture pipelines

### T-003 Accessibility selection capture provider
- Type: `feature`
- Estimate: `1-1.5 days`
- Dependencies: T-001
- Scope:
- Build `AXCaptureProvider` for frontmost Preview app.
- Extract selected text from focused UI element when available.
- Detect and report missing Accessibility permission.
- Deliverables:
- Service API: `getSelectedText() -> Result<String, CaptureError>`
- Permission status helper.
- DoD:
- Returns selected Preview text on supported PDFs.
- Returns actionable error when permission is missing or no selection exists.

### T-004 Copy fallback provider with clipboard restore
- Type: `feature`
- Estimate: `0.5-1 day`
- Dependencies: T-003
- Scope:
- Implement fallback capture by simulating copy and reading pasteboard.
- Preserve and restore previous clipboard payload.
- Add timeout and safety guards.
- Deliverables:
- Service API: `getSelectedTextViaCopyFallback()`
- Tests for clipboard snapshot/restore behavior.
- DoD:
- Fallback succeeds when AX selection is empty but copy works.
- Clipboard restoration is verified for text payloads.

### T-005 Active document path + PDF text extraction
- Type: `feature`
- Estimate: `1-1.5 days`
- Dependencies: T-003
- Scope:
- Resolve active Preview document path from Accessibility metadata/window title heuristics.
- Extract full text via PDFKit.
- Return structured metadata (page count, extracted char count).
- Deliverables:
- Service API: `getDocumentText() -> Result<DocumentTextPayload, CaptureError>`
- DoD:
- Document mode works on text-based local PDFs.
- Errors clearly indicate path resolution failure vs extraction failure.

### T-006 OCR fallback for scanned pages
- Type: `feature`
- Estimate: `1.5-2 days`
- Dependencies: T-005
- Scope:
- Add optional Vision OCR fallback when page text is empty.
- Add configurable limits (max pages, timeout budget).
- Merge OCR text with extracted text in reading order.
- Deliverables:
- OCR-enabled extraction pipeline behind setting flag.
- DoD:
- Scanned PDF pages can produce readable output when OCR is enabled.
- OCR can be disabled globally.

## Chunk C: Playback and interface

### T-007 Playback engine state machine
- Type: `core`
- Estimate: `1 day`
- Dependencies: T-002, T-003
- Scope:
- Implement `PlaybackEngine` with states:
- idle
- running
- paused
- stopped
- Wire schedule/tick logic using ReaderCore delay calculations.
- Expose progress and current chunk updates.
- Deliverables:
- Test-covered state machine and scheduler.
- DoD:
- Start/pause/resume/stop behavior is deterministic.
- End-of-queue transitions to stopped cleanly.

### T-008 Overlay reader window and RSVP rendering
- Type: `feature`
- Estimate: `1-1.5 days`
- Dependencies: T-007
- Scope:
- Build overlay window with anchor line, pivot highlight, progress, and WPM label.
- Keep overlay always-on-top and non-disruptive.
- Hook playback engine updates to UI render.
- Deliverables:
- Functional overlay UI for live RSVP playback.
- DoD:
- Words advance visually at expected cadence.
- Pause/resume/stop immediately reflect in UI state.

### T-009 Controller panel + settings persistence
- Type: `feature`
- Estimate: `1 day`
- Dependencies: T-008
- Scope:
- Add small movable controller with:
- Mode select (`Selection`/`Document`)
- WPM and chunk size inputs
- Start/Pause/Stop actions
- Persist settings and controller position.
- Deliverables:
- `SettingsStore` and controller UI integration.
- DoD:
- Settings and position survive app relaunch.
- Controller can launch playback in either mode.

### T-010 Hotkeys and command routing
- Type: `feature`
- Estimate: `0.5-1 day`
- Dependencies: T-007, T-008
- Scope:
- Register and handle global shortcuts for start/toggle and stop.
- Route actions to current mode and playback state.
- Protect typing/edit contexts where relevant.
- Deliverables:
- `HotkeyService` integrated with playback + capture.
- DoD:
- Hotkeys work reliably while Preview is focused.
- Toggle semantics are consistent (start/pause/resume).

## Chunk D: Hardening and release

### T-011 Error UX, permission onboarding, and diagnostics
- Type: `polish`
- Estimate: `1 day`
- Dependencies: T-009, T-010
- Scope:
- Add first-run permission prompts and inline remediation guidance.
- Add toast/banner errors for common failures.
- Add lightweight diagnostics panel/logging for local debugging.
- Deliverables:
- Clear UX for denied permissions and extraction failure states.
- DoD:
- Every major failure path has user-visible explanation and next step.

### T-012 Manual QA matrix, stress checks, and release scripts
- Type: `qa`
- Estimate: `1 day`
- Dependencies: T-006, T-011
- Scope:
- Define manual test matrix:
- text PDFs
- scanned PDFs
- short/long documents
- missing permissions
- Add scripts for repeatable build/test/package for local distribution.
- Deliverables:
- `docs/QA.md`
- `scripts/` for build + package.
- DoD:
- QA checklist completed with pass/fail notes.
- Releasable app bundle generated locally.

## Suggested execution order

1. T-001
2. T-002
3. T-003
4. T-004 and T-005 (`parallel`)
5. T-006
6. T-007
7. T-008
8. T-009 and T-010 (`parallel`)
9. T-011
10. T-012

## Suggested branch strategy

- `main`: always releasable.
- Feature branches:
- `peter/t-001-scaffold`
- `peter/t-002-reader-core`
- etc.

Each ticket should produce one focused PR-sized commit series.
