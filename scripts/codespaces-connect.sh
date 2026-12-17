#!/usr/bin/env bash
# Start a Codespace, prepare the local model, forward its API port to this
# machine, and stop the Codespace when this script exits (unless KEEP_RUNNING=1).
set -euo pipefail

REPO="${REPO:-Sky-Rocket-Production/fuel}"
CODESPACE="${CODESPACE:-}"
REMOTE_PORT="${REMOTE_PORT:-11434}"
LOCAL_PORT="${LOCAL_PORT:-11434}"
MAX_WAIT="${MAX_WAIT:-180}"
STOP_ON_EXIT="${STOP_ON_EXIT:-1}"
CORES="${CORES:-4}"
USAGE="${USAGE:-1}"
FORWARD_PID=""
USAGE_OPEN=0
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

if ! command -v gh >/dev/null 2>&1; then
  echo "error: gh is required; install it and run: gh auth refresh -h github.com -s codespace" >&2
  exit 1
fi

state_of() {
  gh codespace list -R "$REPO" --json name,state \
    --jq ".[] | select(.name == \"$CODESPACE\") | .state"
}

if [ -z "$CODESPACE" ]; then
  CODESPACE=$(gh codespace list -R "$REPO" --json name,lastUsedAt \
    --jq 'sort_by(.lastUsedAt) | reverse | .[0].name // empty')
fi
if [ -z "$CODESPACE" ]; then
  echo "error: no Codespace for ${REPO}; create one at https://github.com/codespaces (4-core / 16 GB)" >&2
  exit 1
fi

stop_codespace() {
  local status=$?
  if [ -n "$FORWARD_PID" ]; then
    kill "$FORWARD_PID" 2>/dev/null || true
  fi
  if [ "$STOP_ON_EXIT" = "1" ]; then
    gh codespace stop -c "$CODESPACE" >/dev/null 2>&1 \
      || echo "could not stop ${CODESPACE}; stop it at https://github.com/codespaces" >&2
    if [ "$USAGE_OPEN" = "1" ]; then
      bash "${SCRIPT_DIR}/codespaces-usage.sh" stop >/dev/null 2>&1 || true
    fi
  else
    echo "leaving ${CODESPACE} running; stop it with: gh codespace stop -c ${CODESPACE}"
    if [ "$USAGE_OPEN" = "1" ]; then
      echo "usage session left open; close it with: bash scripts/codespaces-usage.sh stop"
    fi
  fi
  exit "$status"
}
trap stop_codespace EXIT

case "$(state_of)" in
  Available) ;;
  Shutdown | Stopped)
    echo "== Starting ${CODESPACE} =="
    gh api -X POST "user/codespaces/${CODESPACE}/start" >/dev/null
    ;;
  *) ;;
esac

for _ in $(seq 1 "$MAX_WAIT"); do
  [ "$(state_of)" = "Available" ] && break
  sleep 1
done
if [ "$(state_of)" != "Available" ]; then
  echo "error: ${CODESPACE} did not become Available within ${MAX_WAIT}s" >&2
  exit 1
fi

if [ "$USAGE" = "1" ]; then
  if bash "${SCRIPT_DIR}/codespaces-usage.sh" start "$CODESPACE" "$CORES" >/dev/null; then
    USAGE_OPEN=1
  else
    echo "warning: core-hour tracking was not started" >&2
  fi
fi

echo "== Preparing Ollama and the model in ${CODESPACE} =="
gh codespace ssh -c "$CODESPACE" -- 'cd /workspaces/fuel && bash scripts/setup-codespaces.sh'

if curl -fsS "http://127.0.0.1:${LOCAL_PORT}/api/tags" >/dev/null 2>&1; then
  echo "error: something already answers on 127.0.0.1:${LOCAL_PORT}; set LOCAL_PORT to a free port" >&2
  exit 1
fi

echo "== Forwarding ${REMOTE_PORT} to 127.0.0.1:${LOCAL_PORT} =="
gh codespace ports forward "${REMOTE_PORT}:${LOCAL_PORT}" -c "$CODESPACE" &
FORWARD_PID=$!
sleep 2

cat <<EOF
Ready. From this machine:
  export OPENAI_BASE_URL=http://127.0.0.1:${LOCAL_PORT}/v1
  export OPENAI_API_KEY=ollama
  export MODEL=local-tuned

Press Ctrl+C to close the tunnel and stop the Codespace.
EOF

wait "$FORWARD_PID"
