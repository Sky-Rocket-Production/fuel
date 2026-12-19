#!/usr/bin/env bash
# Standalone GitHub Codespaces setup for a local LLM served by llama.cpp.
# Weights stay in /workspaces/.hf_cache, outside the repository, and nothing is
# shared with other platforms.
set -euo pipefail

MODEL_REPO="${MODEL_REPO:-bartowski/openai_gpt-oss-20b-GGUF}"
MODEL_FILE="${MODEL_FILE:-openai_gpt-oss-20b-IQ4_XS.gguf}"
CONTEXT="${CONTEXT:-16384}"
THREADS="${THREADS:-$(nproc)}"
BATCH_THREADS="${BATCH_THREADS:-$THREADS}"
HF_HOME="${HF_HOME:-/workspaces/.hf_cache}"
PORT="${PORT:-8080}"
LLAMA_DIR="${LLAMA_DIR:-$HOME/llama.cpp}"

echo "== Resources =="
echo "vCPU: ${THREADS} (batch ${BATCH_THREADS})"
lscpu | grep -E "Model name|^CPU\(s\)|Thread\(s\) per core|Core\(s\) per socket" || true
free -h
df -h /workspaces

avail_kb=$(df -Pk /workspaces | awk 'NR == 2 { print $4 }')
if [ "$avail_kb" -lt 14680064 ]; then
  echo "warning: less than 14 GiB free on /workspaces; delete unused models before downloading another" >&2
fi

echo "== Building llama.cpp with the CPU's own instruction set =="
if ! command -v cmake >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq build-essential cmake git libcurl4-openssl-dev
fi
if [ ! -d "$LLAMA_DIR/.git" ]; then
  git clone --depth 1 https://github.com/ggml-org/llama.cpp "$LLAMA_DIR"
else
  git -C "$LLAMA_DIR" pull --ff-only
fi
cmake -S "$LLAMA_DIR" -B "$LLAMA_DIR/build" -DGGML_NATIVE=ON -DCMAKE_BUILD_TYPE=Release -DLLAMA_CURL=ON
cmake --build "$LLAMA_DIR/build" -j"$THREADS" --target llama-server llama-bench
mkdir -p "$HOME/bin"
cp "$LLAMA_DIR/build/bin/llama-server" "$LLAMA_DIR/build/bin/llama-bench" "$HOME/bin/"
# The build tree is several GB; the binaries are all that is kept.
rm -rf "$LLAMA_DIR/build"

echo "== Downloading ${MODEL_REPO}/${MODEL_FILE} into ${HF_HOME} =="
export HF_HOME
python3 -m pip install --quiet --user huggingface_hub
model_path=$(python3 - "$MODEL_REPO" "$MODEL_FILE" <<'PY'
import sys
from pathlib import Path
from huggingface_hub import hf_hub_download
print(hf_hub_download(sys.argv[1], sys.argv[2]))
PY
)
echo "model: ${model_path}"
df -h /workspaces

cat >"$HOME/run-llama-server.sh" <<EOF
#!/usr/bin/env bash
# Starts the local endpoint on 127.0.0.1:${PORT}; forward it with gh codespace ports.
set -euo pipefail
exec taskset -c 0-$((THREADS - 1)) "\$HOME/bin/llama-server" \\
  -m "$model_path" \\
  --host 127.0.0.1 --port ${PORT} \\
  -c ${CONTEXT} -fa on -ctk q8_0 -ctv q8_0 \\
  -t ${THREADS} -tb ${BATCH_THREADS} \\
  --mlock --jinja --spec-type ngram-simple
EOF
chmod +x "$HOME/run-llama-server.sh"

echo "== Benchmark =="
echo "Start the server, then measure:"
echo "  $HOME/run-llama-server.sh"
echo "  gh codespace ports forward ${PORT}:${PORT} -c <codespace-name>"
echo "  curl -s http://127.0.0.1:${PORT}/completion -H 'Content-Type: application/json' \\"
echo "    -d '{\"prompt\":\"def fib(n):\",\"n_predict\":256,\"temperature\":0}' | python3 -m json.tool | grep -A8 timings"
echo "If RAM is near the limit, lower CONTEXT (16384 -> 8192) or use -ctk q4_0 -ctv q4_0."
echo "== Stop when done (billing uses active core-hours) =="
echo "  gh codespace stop"
