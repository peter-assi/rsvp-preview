#!/usr/bin/env bash
set -euo pipefail

# Clean restart to avoid stale background instances holding old hotkeys.
pkill -x rsvp-preview-reader >/dev/null 2>&1 || true

swift run rsvp-preview-reader
