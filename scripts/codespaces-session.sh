#!/usr/bin/env bash
# Run one command in a GitHub Codespace, then stop the machine so active
# core-hours end. Run this inside the Codespace, not on the local machine.
set -euo pipefail

if [ "$#" -eq 0 ]; then
  echo "usage: $0 <command> [args...]" >&2
  exit 2
fi

if [ -z "${CODESPACE_NAME:-}" ]; then
  echo "error: CODESPACE_NAME is not set; run this inside a GitHub Codespace." >&2
  exit 1
fi

stop_codespace() {
  status=$?
  if command -v gh >/dev/null 2>&1 && gh codespace stop -c "$CODESPACE_NAME"; then
    echo "codespace ${CODESPACE_NAME} stopped"
  else
    echo "could not stop ${CODESPACE_NAME} automatically; stop it at https://github.com/codespaces" >&2
  fi
  exit "$status"
}
trap stop_codespace EXIT

if [ -n "${MAX_MINUTES:-}" ]; then
  timeout --signal=TERM "${MAX_MINUTES}m" "$@"
else
  "$@"
fi
