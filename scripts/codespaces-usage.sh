#!/usr/bin/env bash
# Track Codespaces core-hours from this machine and publish an aggregate
# JSON that the beacon dashboard can read. No billing token is needed.
set -euo pipefail

STATE="${STATE:-$HOME/.local/state/codespaces-usage.jsonl}"
OUT="${OUT:-data/codespaces-usage.json}"
MONTHLY_CORE_HOURS="${MONTHLY_CORE_HOURS:-120}"
CORES="${CORES:-4}"
CODESPACE="${CODESPACE:-}"

case "$MONTHLY_CORE_HOURS" in
  *[!0-9]* | "") echo "error: MONTHLY_CORE_HOURS must be an integer" >&2; exit 1 ;;
esac

month=$(date -u +%Y-%m)
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
mkdir -p "$(dirname "$STATE")" "$(dirname "$OUT")"
touch "$STATE"

start() {
  local name="${1:-${CODESPACE:-unknown}}"
  local cores="${2:-$CORES}"
  if [ "$(tail -n1 "$STATE" | awk '{ print $1 }')" = "START" ]; then
    echo "error: a session is already open in $STATE; run stop first" >&2
    exit 1
  fi
  printf 'START %s %s %s\n' "$now" "$cores" "$name" >>"$STATE"
  echo "started: $name ($cores cores) at $now"
}

report() {
  local entries used remaining
  entries=$(awk -v month="$month" '$2 ~ "^" month { print }' "$STATE")
  used=$(printf '%s\n' "$entries" | awk '$1 == "STOP" { sum += $5 } $1 == "ADJUST" { sum += $3 } END { printf "%.2f", sum + 0 }')
  remaining=$(awk -v used="$used" -v total="$MONTHLY_CORE_HOURS" 'BEGIN { printf "%.2f", total - used }')
  printf '{\n  "month": "%s",\n  "monthly_core_hours": %s,\n  "used_core_hours": %s,\n  "remaining_core_hours": %s,\n  "updated_at": "%s"\n}\n' \
    "$month" "$MONTHLY_CORE_HOURS" "$used" "$remaining" "$now" >"$OUT"
  echo "used: $used core-hours, remaining: $remaining of $MONTHLY_CORE_HOURS" >&2
  echo "$OUT"
}

seed() {
  local amount="${1:-}"
  if ! awk -v a="$amount" 'BEGIN { exit !(a ~ /^[0-9]+([.][0-9]+)?$/) }'; then
    echo "error: seed takes one non-negative number of core-hours, e.g. 12.5" >&2
    exit 1
  fi
  printf 'ADJUST %s %s prior-usage\n' "$now" "$amount" >>"$STATE"
  echo "seeded: $amount core-hours" >&2
  report >/dev/null
}

publish() {
  report >/dev/null
  echo "$OUT"
  echo "publish it for beacon: git add $OUT && git commit -m 'chore(codespaces): publish core-hour usage' && git push" >&2
}

stop() {
  local last started_at cores name started elapsed hours core_hours
  last=$(tail -n1 "$STATE")
  if [ "${last%% *}" != "START" ]; then
    echo "error: no open START entry in $STATE" >&2
    exit 1
  fi
  read -r _ started_at cores name <<<"$last"
  started=$(date -u -d "$started_at" +%s)
  elapsed=$(($(date -u +%s) - started))
  hours=$(awk -v s="$elapsed" 'BEGIN { printf "%.4f", s / 3600 }')
  core_hours=$(awk -v h="$hours" -v c="$cores" 'BEGIN { printf "%.4f", h * c }')
  printf 'STOP %s %s %s %s\n' "$now" "$name" "$hours" "$core_hours" >>"$STATE"
  echo "stopped: $name after ${hours}h = ${core_hours} core-hours"
  report >/dev/null
}

case "${1:-}" in
  start) shift; start "$@" ;;
  stop) stop ;;
  report) report ;;
  seed) shift; seed "$@" ;;
  publish) publish ;;
  *)
    echo "usage: $0 {start [codespace] [cores]|stop|report|seed <core-hours>|publish}" >&2
    exit 2
    ;;
esac
