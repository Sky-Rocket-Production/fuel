#!/usr/bin/env bash
# Checks the connect helper's failure path without a Codespace or network.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat >"$tmp/gh" <<'EOF'
#!/usr/bin/env bash
if [ "$1" = "codespace" ] && [ "$2" = "list" ]; then
  exit 0
fi
echo "unexpected gh call: $*" >&2
exit 99
EOF
chmod +x "$tmp/gh"

if PATH="$tmp:$PATH" REPO=example/repo bash "$root/scripts/codespaces-connect.sh" 2>"$tmp/err"; then
  echo "expected failure when no Codespace exists" >&2
  exit 1
fi
grep -q "no Codespace for example/repo" "$tmp/err"
