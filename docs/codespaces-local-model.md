# Local model on GitHub Codespaces

Standalone setup for a local LLM inside one GitHub Codespaces machine. It keeps its
own model cache, endpoint and configuration; it does not share storage, tunnels, API
keys or RPC with Colab, Cloud Shell, mybinder.org or any other platform. Turning one
of those off does not affect this setup.

The repository stays public and carries only the script and this guide. Model weights
live in `/workspaces/.ollama`, outside git, and are never committed.

## Machine choice and core-hours

Codespaces bills **core-hours** while the codespace is active: a machine with N cores
uses N core-hours per active hour. Personal accounts include 120 core-hours and
15 GB-month of storage per month.

| Machine | Core-hours per hour | Hours per month | Use |
| --- | --- | --- | --- |
| 2-core / 8 GB | 2 | 60 | Small models only |
| **4-core / 16 GB** | **4** | **30** | **Practical free-tier ceiling**; default for `qwen3.5:4b` |
| 8-core / 32 GB | 8 | 15 | Not always offered on Free; short benchmarks only if available |

Storage is counted while the codespace exists, even when it is stopped. A 13 GB model
left only about 3 GB free on the 32 GB disk, so delete models you are not using:
`ollama rm local-tuned <model>`. Delete codespaces you no longer use as well.

## Memory limit on 4-core / 16 GB

The 16 GB machine has about 13 GiB available, with no swap. `gpt-oss:20b` alone needs
about 12.8 GiB for weights plus KV cache, and `llama-server` is killed during load on
this machine. Do not use 13 GB-class models on 16 GB; the setup script rejects
`gpt-oss:20b` unless RAM is above 24 GiB (`ALLOW_LOW_RAM=1` overrides for testing).
The heaviest reliable choice here is a 4B-class model.

## Model gate

Accept a model only when it measures **at least 10 tokens/second**; stop at the
strongest model that passes on the chosen machine. Measure efficiency with:

```text
tokens per core-hour = tokens/second * 3600 / cores
```

A 10 tok/s run on 4 cores is 9,000 tokens/core-hour. An 8-core machine must reach
20 tok/s to match it, so 4 cores is the default.

Ladder on 4-core / 16 GB:

1. `qwen3.5:4b` (Q4) - default in the setup script; fits RAM and storage comfortably.
2. `qwen3:4b` - fallback if the `qwen3.5:4b` tag is unavailable.
3. `qwen3:1.7b` or `qwen3:0.6b` - fallback if 4B measures below 10 tok/s.

`qwen3.5:9b` can be tested if stronger quality is needed, but 4 vCPU may stay below
10 tok/s; keep it only if measured. Check `df -h /workspaces` before pulling and remove
the previous model first.

## Setup and benchmark

1. Open `Sky-Rocket-Production/fuel` -> **Code -> Codespaces -> New with options**,
   branch `main`, machine **4-core / 16 GB**.
2. In the codespace terminal:

   ```bash
   bash scripts/setup-codespaces.sh
   ```

   Overrides: `MODEL=qwen3:4b`, `THREADS=4`, `CONTEXT=2048`, `TUNED_NAME=...`.
   The script checks RAM and disk, installs Ollama if missing, stores weights in
   `/workspaces/.ollama/models`, starts Ollama on `127.0.0.1:11434`, pulls the model,
   and creates `local-tuned` with `num_thread` set to the vCPU count and `num_ctx` to
   the configured context.

3. Measure decode speed with the eval rate printed by `--verbose`:

   ```bash
   ollama run --verbose local-tuned "Explain briefly how TCP works"
   ```

   If eval rate is below 10 tok/s, delete the model and rerun with a smaller one:

   ```bash
   ollama rm local-tuned qwen3.5:4b
   MODEL=qwen3:1.7b THREADS=4 CONTEXT=2048 bash scripts/setup-codespaces.sh
   ```

4. Call the local API:

   ```bash
   curl -s http://127.0.0.1:11434/api/generate -d '{
     "model": "local-tuned",
     "prompt": "Explain briefly how TCP works",
     "stream": false
   }'
   ```

   From the local machine, forward port `11434` in the Codespaces **Ports** tab and
   keep the port **Private**. Do not expose it publicly.

5. Stop as soon as the session is done:

   ```bash
   gh codespace stop
   ```

   Or run the whole command through the session wrapper, which stops the machine
   when the command exits or is interrupted:

   ```bash
   bash scripts/codespaces-session.sh ollama run --verbose local-tuned "Explain briefly how TCP works"
   MAX_MINUTES=20 bash scripts/codespaces-session.sh ollama run --verbose local-tuned "Explain briefly how TCP works"
   ```

   Set **Default idle timeout** to 5 minutes at
   <https://github.com/settings/codespaces> as a safety net, lower the timeout in
   GitHub **Settings -> Codespaces**, and delete old codespaces so storage does not
   accumulate.

## Connect from the local machine

Once `gh` has the `codespace` scope (`gh auth refresh -h github.com -s codespace`),
this repository's helper starts the Codespace, prepares Ollama and the model, forwards
port `11434`, and stops the Codespace when you press Ctrl+C:

```bash
bash scripts/codespaces-connect.sh
```

It exports nothing into your shell; it prints the values to use:

```bash
export OPENAI_BASE_URL=http://127.0.0.1:11434/v1
export OPENAI_API_KEY=ollama
export MODEL=local-tuned
```

Overrides: `CODESPACE=<name>`, `LOCAL_PORT=11435`, `KEEP_RUNNING=1` (leave the
Codespace running after exit), `REPO=owner/repo`, `MAX_WAIT=300`, `CORES=8`,
`USAGE=0` (disable core-hour tracking).

The `.devcontainer/devcontainer.json` also starts the setup on every Codespace start
and marks port `11434` private. An existing Codespace must be rebuilt once to pick up
devcontainer changes; the connect helper works without a rebuild.

## Tracking core-hours

The connect helper records every session locally and prints the running total when it
stops the Codespace:

```text
stopped: <codespace> after 1.2500h = 5.0000 core-hours
used: 5.00 core-hours, remaining: 115.00 of 120
```

For sessions started outside the helper, record the boundaries yourself:

```bash
bash scripts/codespaces-usage.sh start [codespace] [cores]
bash scripts/codespaces-usage.sh stop
bash scripts/codespaces-usage.sh report
```

If usage already happened before tracking began, seed the month once with the
core-hours GitHub reported; it is added to the local total:

```bash
bash scripts/codespaces-usage.sh seed 12.5
```

To publish the aggregate for beacon, write the report and commit it:

```bash
bash scripts/codespaces-usage.sh publish
git add data/codespaces-usage.json
git commit -m "chore(codespaces): publish core-hour usage"
git push
```

State lives in `~/.local/state/codespaces-usage.jsonl`; only timestamps, core counts,
core-hours and the Codespace name are stored. The committed report is
`data/codespaces-usage.json`:

```json
{
  "month": "2026-12",
  "monthly_core_hours": 120,
  "used_core_hours": 5.0,
  "remaining_core_hours": 115.0,
  "updated_at": "2026-12-17T03:00:00Z"
}
```

`MONTHLY_CORE_HOURS` (default `120`), `STATE`, `OUT` and `CORES` are overridable. The
figures are estimates from local activity; they differ from GitHub billing if a
Codespace was started or stopped elsewhere, or was left running past the idle
timeout. The authoritative number remains the Codespaces usage page under
<https://github.com/settings/billing>.

To let the beacon dashboard read the figures, commit the aggregate JSON with
`codespaces-usage.sh publish`; beacon validates it and renders used/remaining
core-hours. No billing token or personal billing data is needed for this path.

## Using the model

Interactive chat inside the Codespace:

```bash
ollama run local-tuned
```

One question with the measured decode rate:

```bash
ollama run --verbose local-tuned "Explain briefly how TCP works"
```

On the 4-core / 16 GB machine, `qwen3.5:4b` measured about 8.65 tokens/second decode
and 15.1 tokens/second prompt evaluation. Treat the gate above as the decision point:
keep the model if it is fast enough for the session, otherwise move down the ladder.

Call the Ollama API:

```bash
curl -s http://127.0.0.1:11434/api/generate -d '{
  "model": "local-tuned",
  "prompt": "Explain briefly how TCP works",
  "stream": false
}'
```

After `scripts/codespaces-connect.sh` is running, any OpenAI-compatible client on the
local machine can use the forwarded endpoint:

```bash
export OPENAI_BASE_URL=http://127.0.0.1:11434/v1
export OPENAI_API_KEY=ollama
export MODEL=local-tuned

curl -s "$OPENAI_BASE_URL/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"local-tuned","messages":[{"role":"user","content":"Hello"}]}'
```

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `llama-server process has terminated: signal: terminated` | Model weights do not fit in RAM | Use a 4B-class model on 16 GB; the setup script rejects `gpt-oss:20b` below 24 GiB |
| `no space left on device` | The 32 GB disk is full of old models | `ollama rm local-tuned <model>`, then check `df -h /workspaces` |
| `pull model manifest: file does not exist` | The model tag is unavailable | Retry with `MODEL=qwen3:4b` |
| `Must have admin rights` or a missing `codespace` scope | `gh` is not authorised for Codespaces | `gh auth refresh -h github.com -s codespace` |
| Port `11434` is already in use | Another local service owns the port | `LOCAL_PORT=11435 bash scripts/codespaces-connect.sh` |
| Setup does not run on start | The existing Codespace predates `.devcontainer` | Rebuild the Codespace once, or run `bash scripts/setup-codespaces.sh` manually |
| `git pull` reports non-fast-forward | `main` was rewritten | Confirm `git status` is clean, then `git fetch origin && git reset --hard origin/main` |

## Techniques that save core-hours

1. **Fewer generated tokens**: keep prompts short, summarize chat history, cap output
   length, and use small reasoning budgets for routine questions. This often saves more
   than any runtime tweak.
2. **Small context**: context 2048-4096 instead of 16k+; less KV memory and faster
   prefill.
3. **Right threads**: `THREADS` or `num_thread` must equal the real vCPU count; cgroup
   misdetection in containers can slow generation dramatically.
4. **Reuse the cache**: weights download once into `/workspaces/.ollama`; reuse the
   codespace instead of recreating it, and delete it when finished.
5. **No background server**: an active server still bills active hours. Stop the
   codespace, not just the process.
6. **Do not force oversized models**: loading a 13 GB model on 16 GB wastes tens of
   seconds of active core-hours and gets killed before the first token. Measure the
   smaller model instead.

## Security

- No model weights, tokens or secrets in the repository; `.ollama/` is ignored.
- Keep port forwarding private; never publish an unauthenticated endpoint.
- Use Codespaces secrets for per-session credentials, not files in the repository.
- Public-repository content is read-only for visitors; they cannot see your
  codespace cache or terminal.

## Validation

CI checks `bash -n` on the Codespaces scripts, the session wrapper usage errors, the
connect helper's no-Codespace failure, the devcontainer JSON, and the existing Python
tests (`python3 -m unittest scripts/test_table_row.py`).
