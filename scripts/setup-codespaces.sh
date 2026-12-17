#!/usr/bin/env bash
# Standalone GitHub Codespaces setup for a local LLM. Model weights stay in
# /workspaces/.ollama, outside the repository, and nothing is shared with other
# platforms.
set -euo pipefail

MODEL="${MODEL:-qwen3.5:4b}"
CONTEXT="${CONTEXT:-4096}"
THREADS="${THREADS:-$(nproc)}"
OLLAMA_MODELS="${OLLAMA_MODELS:-/workspaces/.ollama/models}"
OLLAMA_HOST="${OLLAMA_HOST:-127.0.0.1:11434}"
TUNED_NAME="${TUNED_NAME:-local-tuned}"
MODELFILE="${OLLAMA_MODELS}/../Modelfile.${TUNED_NAME}"

mem_kb=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
if [ "$MODEL" = "gpt-oss:20b" ] && [ "$mem_kb" -lt 25165824 ] && [ "${ALLOW_LOW_RAM:-0}" != "1" ]; then
  echo "error: gpt-oss:20b needs ~13 GiB for weights and was killed on a 16 GiB machine; use MODEL=qwen3.5:4b or a machine with >24 GiB RAM (ALLOW_LOW_RAM=1 overrides)." >&2
  exit 1
fi

echo "== Resources =="
echo "vCPU: ${THREADS}"
free -h
df -h /workspaces
avail_kb=$(df -Pk /workspaces | awk 'NR == 2 { print $4 }')
if [ "$avail_kb" -lt 14680064 ]; then
  echo "warning: less than 14 GiB free on /workspaces; delete unused models before pulling another" >&2
fi

if ! command -v ollama >/dev/null 2>&1; then
  echo "== Installing Ollama =="
  curl -fsSL https://ollama.com/install.sh | sh
fi

export OLLAMA_MODELS OLLAMA_HOST OLLAMA_CONTEXT_LENGTH="${CONTEXT}"

if ! curl -fsS "http://${OLLAMA_HOST}/api/tags" >/dev/null 2>&1; then
  echo "== Starting Ollama on ${OLLAMA_HOST} =="
  nohup ollama serve >/tmp/ollama-codespaces.log 2>&1 &
  for _ in $(seq 1 30); do
    curl -fsS "http://${OLLAMA_HOST}/api/tags" >/dev/null 2>&1 && break
    sleep 1
  done
fi

echo "== Pulling ${MODEL} into ${OLLAMA_MODELS} =="
ollama pull "$MODEL"

mkdir -p "$(dirname "$MODELFILE")"
cat >"$MODELFILE" <<EOF
FROM ${MODEL}
PARAMETER num_thread ${THREADS}
PARAMETER num_ctx ${CONTEXT}
EOF
ollama create "$TUNED_NAME" -f "$MODELFILE"

echo "== Benchmark =="
echo "ollama run --verbose ${TUNED_NAME} \"Explain briefly how TCP works\""
echo "Keep the model only if eval rate is >= 10 tokens/s; otherwise rerun with:"
echo "  MODEL=qwen3:4b THREADS=${THREADS} bash scripts/setup-codespaces.sh"
echo "Free disk first if switching models: ollama rm ${TUNED_NAME} ${MODEL}"
echo "== Stop when done (billing uses active core-hours) =="
echo "  gh codespace stop"
