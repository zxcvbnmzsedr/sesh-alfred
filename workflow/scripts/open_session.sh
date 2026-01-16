#!/usr/bin/env bash
set -euo pipefail

session="${1:-}"
if [[ -z "$session" ]]; then
  exit 0
fi

if ! command -v sesh >/dev/null 2>&1; then
  exit 0
fi

sesh connect --switch "$session"

terminal_app="${SESH_TERMINAL_APP:-Ghostty}"
open -a "$terminal_app"
