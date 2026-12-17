#!/usr/bin/env bash
# Checks usage accounting with a fixed log, no Codespace or gh needed.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
month=$(date -u +%Y-%m)

cat >"$tmp/state.jsonl" <<EOF
START ${month}-01T10:00:00Z 4 demo
STOP ${month}-01T11:00:00Z demo 1.0000 4.0000
START ${month}-02T10:00:00Z 2 demo
STOP ${month}-02T11:00:00Z demo 1.0000 2.0000
ADJUST ${month}-03T10:00:00Z 1.5000 prior-usage
EOF

STATE="$tmp/state.jsonl" OUT="$tmp/out.json" MONTHLY_CORE_HOURS=120 \
  bash "$root/scripts/codespaces-usage.sh" report >/dev/null 2>&1

python3 - "$tmp/out.json" <<'EOF'
import json, sys
data = json.load(open(sys.argv[1]))
assert data["used_core_hours"] == 7.5, data
assert data["remaining_core_hours"] == 112.5, data
assert data["monthly_core_hours"] == 120
EOF

STATE="$tmp/roundtrip.jsonl" OUT="$tmp/roundtrip.json" CODESPACE=test \
  bash "$root/scripts/codespaces-usage.sh" start >/dev/null
STATE="$tmp/roundtrip.jsonl" OUT="$tmp/roundtrip.json" \
  bash "$root/scripts/codespaces-usage.sh" stop >/dev/null
grep -q '^STOP ' "$tmp/roundtrip.jsonl"
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$tmp/roundtrip.json"

STATE="$tmp/seed.jsonl" OUT="$tmp/seed.json" \
  bash "$root/scripts/codespaces-usage.sh" seed 2.5 >/dev/null
STATE="$tmp/seed.jsonl" OUT="$tmp/seed.json" \
  bash "$root/scripts/codespaces-usage.sh" publish >/dev/null 2>&1
python3 - "$tmp/seed.json" <<'EOF'
import json, sys
data = json.load(open(sys.argv[1]))
assert data["used_core_hours"] == 2.5, data
assert data["remaining_core_hours"] == 117.5, data
EOF

if STATE="$tmp/seed.jsonl" OUT="$tmp/seed.json" \
  bash "$root/scripts/codespaces-usage.sh" seed not-a-number >/dev/null 2>"$tmp/seed-err"; then
  echo "expected a failure for an invalid seed" >&2
  exit 1
fi
grep -q "non-negative number" "$tmp/seed-err"

STATE="$tmp/open.jsonl" OUT="$tmp/x.json" bash "$root/scripts/codespaces-usage.sh" start >/dev/null
if STATE="$tmp/open.jsonl" OUT="$tmp/x.json" bash "$root/scripts/codespaces-usage.sh" start >/dev/null 2>"$tmp/err"; then
  echo "expected a failure when a session is already open" >&2
  exit 1
fi
grep -q "session is already open" "$tmp/err"
