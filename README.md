# fuel

LLM APIs the project can call — the base URL, what the `Tier` column gives you, and
the key. Tiers run from a trial long enough to test up to a paid plan.

Profiles: **Documentation or content**; **Automation or CI**. Every rule this
repository follows is the shared set in
[`Sky-Rocket-Production/.github/docs`](https://github.com/Sky-Rocket-Production/.github/tree/main/docs);
nothing here restates one.

<p align="center">
  <a href="https://github.com/Sky-Rocket-Production/fuel/actions/workflows/ci.yml"><img src="https://github.com/Sky-Rocket-Production/fuel/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>

A table starts empty and fills in as a provider is verified, so every row is one
somebody actually called. A row that stops answering comes out.

## Start in 30 seconds

1. Pick a provider below and open its **Get key** link. Most need only an email.
2. Set the two values it gives you:

```bash
export BASE_URL="https://api.groq.com/openai/v1"   # from the table
export API_KEY="gsk_..."                           # from Get key
```

3. Check the key is alive:

```bash
curl -s "$BASE_URL/models" -H "Authorization: Bearer $API_KEY" | head -c 300
```

Any tool that takes `baseURL` + `apiKey` works — only the base URL and key change.
The endpoint is OpenAI-compatible unless the row says otherwise.

## Local model on GitHub Codespaces

A standalone Codespaces setup for a local LLM lives in
[`docs/codespaces-local-model.md`](docs/codespaces-local-model.md) and
[`scripts/setup-codespaces.sh`](scripts/setup-codespaces.sh). It defaults to a
4-core/16 GB machine with `qwen3.5:4b` (13 GB models are rejected on 16 GB RAM),
keeps weights outside the repository, and stops at the strongest model that reaches
10 tokens/second. From a local machine,
[`scripts/codespaces-connect.sh`](scripts/codespaces-connect.sh) starts the
Codespace, forwards the API port, and stops it on exit. The guide also covers
[model usage](docs/codespaces-local-model.md#using-the-model), the forwarded
OpenAI-compatible endpoint, and
[troubleshooting](docs/codespaces-local-model.md#troubleshooting).

## Setup & services in use

<!-- table:setup -->

| Component | Role | Config / Path | Port |
| --- | --- | --- | --- |

## BYOK (Bring Your Own Key)

<!-- table:byok -->

| Provider | Base URL | Tier | Get key |
| --- | --- | --- | --- |
| FreePiAI | https://inference.freepi.ai/v1 | Free tier: daily allowance, no card (+5,000/day for 30 days via invite) | [→](https://freepi.ai/?ref=9f8xz8ae) |
| Zhipu AI | https://open.bigmodel.cn/api/paas/v4 | Free tier: 30M tokens/day | [→](https://z.ai/subscribe?ic=SEG5YXKPQ7) |
| AnyRouter | https://anyrouter.dev/api/v1 | Free tier: $5 unlocks free models | [→](https://anyrouter.dev/sign-up?ref=2VXPCND7) |
| BansosGratis | https://bansos.gratis/v1 | Free, 500M tokens/week; 20 RPM | [→](https://t.me/bansosgratis_bot?start=ref_5559704154) |
| CodexFosta | https://codex.fosta.app/v1 | Free daily spins; at least 4/day, reset daily | [→](https://t.me/mmo_api_codex_bot?start=ref5559704154) |
| Alibaba Model Studio | https://dashscope-intl.aliyuncs.com/compatible-mode/v1 | Free, ~1M tokens/model for 90 days | [→](https://www.alibabacloud.com/campaign/benefits?referral_code=A92W2U) |
| MegaNova AI | https://api.meganova.ai/v1 | Free, 550 messages/day; higher quota after $1 deposit | [→](https://console.meganova.ai/register?referral=03a298b0) |
| Agnes AI | https://apihub.agnes-ai.com/v1 | Free models; rate limits apply | [→](https://app.agnes-ai.com/referral/BPIX9M) |
| Api.Airforce | https://api.airforce/v1 | Free, 1 RPM 1K/day | [→](https://api.airforce/signup?ref=fPP4J9oJjnjJJyBM) |
| B.AI | https://api.b.ai/v1 | Free, 1M tokens promo | [→](https://chat.b.ai/chat?invite_code=47GVHF) |
| BazaarLink | https://bazaarlink.ai/api/v1 | Free, 10 RPM 50/day | [→](https://bazaarlink.ai/r/IU6VUcC-u4YxlzWL) |
| BeatAPI | https://api.beatapi.io/v1 | Free, 1 req/min | [→](https://beatapi.io/sign-up?aff=9c5L) |
| BlazeAPI | https://api.blazeapi.org/paid/v1 | Free, 200K tokens/day | [→](https://blazeapi.org/signup?ref=LJQHGRYA) |
| CentAI | https://api.cent-ai.dev/v1 | One-time free signup credit: $0.10 (up to $1 for first 100 accounts) | [→](https://cent-ai.dev/r/2J35XQ) |
| Free AI | https://api.free.ai | Free account: 30K tokens/day | [→](https://free.ai/?ref=mxyXf59AY6I) |
| GonkaBroker | https://proxy.gonkabroker.com/v1 | Free, 1M/month ~6 RPM | [→](https://gonkabroker.com/?ref=95VCQSUJ) |
| Novita AI | https://api.novita.ai/openai/v1 | Free, credit-based; 60 RPM | [→](https://novita.ai/?ref=zgvjodl&utm_source=affiliate) |
| Plugsky | https://plugsky.com/v1 | Free, 500 req/day | [→](https://plugsky.com/?ref=PLEED6D75C) |
| UnoRouter | https://api.unorouter.com/v1 | Free, 1 RPM per model | [→](https://unorouter.com/register?aff=yosU) |
| APINex | https://api.apinex.bond/v1 | Free tier: 25M tokens/day | [→](https://apinex.bond/?ref=GKSX2DP6) |
| Kenari | https://kenari.id/v1 | Free models; daily and per-minute limits | [→](https://kenari.id/code/KNR-3JNWYE) |
| 100MilionSeek | https://100milionseek.top/v1 | Free tier: 100M tokens/day, no card | [→](https://100milionseek.top/?ref=9keksayn) |
| FreeModel | https://freemodel.in/v1 | Free plan: 1M tokens/month, 30 req/min after Telegram verification | [→](https://freemodel.in/register?ref=FM-4CC7A0) |
| FreeTTS | https://freetts.org/api | Free tier: 10K credits | [→](https://freetts.org/?via=tpc-pascal) |
| MalibuTech | https://api.malibu.tech/v1 | Free; 1M free tokens/day on Apple Silicon models | [→](https://malibu.tech/?ref=mb0d436a9a) |
| OrcaRouter | https://api.orcarouter.ai/v1 | Free tier: 0% markup tier | [→](https://www.orcarouter.ai/ref/ref_4b656ff61524cdafa12c) |
| PacketAI | https://api.packet.ai/v1 | Free; Token Factory $0/token until Dec 16 2026, then $0.10/$0.30 per M | [→](https://dash.packet.ai/auth/signup?ref=astro-lion-7404) |
| TokenHarborAI | https://tokenharbor.ai/v1 | Free tier: 60 RPM 1800/hour | [→](https://tokenharbor.ai/login?invite=TH-3ZGZ-FN3C) |
| AIqou | https://aiqou.com/v1 | Free tier: Starter plan, capped at $15 per 5 hours and $105 per week | [→](https://aiqou.com/signup?ref=tpcpascal-e92c) |
| Apify | https://api.apify.com/v2 | Free tier: $10 of usage per month | [→](https://apify.com?fpr=jkx02g) |
| EdgeOne | https://ai-gateway.edgeone.link/v1 | Free; 500K signup tokens | [→](https://www.tencentcloud.com/act/pro/promo?referral_code=YP5R208B&lang=en) |
| Experiential Labs | https://api.experientiallabs.ai/v1 | Free tier: $5 after card | [→](https://platform.experientiallabs.ai/r/sjnp73lg) |
| JoinGonkaAI | https://gate.joingonka.ai/v1 | Free tier: 3M signup tokens | [→](https://gate.joingonka.ai/register?ref=c1f2d34a-cd17-45cc-b759-638e856c6c90) |
| KiwiLLM | https://api.llm.kiwi/v1 | Free; no card, rate-limited fair use | [→](https://www.kiwillm.in/?ref=2fa1a4be-d67f-4295-a0c4-e403cdfbddfa) |
| LLM7 | https://api.llm7.io/v1 | Free tier: 100K tokens/day | [→](https://llm7.io/?r=4Ea) |
| TokenReply | https://api.tokenreply.com/v1 | Free tier: 10 messages/day on free models; Plus $5/month | [→](https://www.tokenreply.com/register?aff=T5MQ) |
| WusRouter | https://api.wusrouter.com/v1 | Free tier: free model routes + daily sign-in tokens; unlimited self-hosted models; Telegram verification | [→](https://wusrouter.com/r/ncRyYnU8BZ) |
| XingChiaPi | https://api.xingchiapi.com | Free tier: $1000 promo community | [→](https://t.me/xingchi66bot?start=inv_5559704154) |
| xKiro | https://api.xkiro.com/v1 | Free tier: 500K tokens/day | [→](https://xkiro.com/ref/YUXZZYP) |

## Sources

<!-- table:source -->

| Source | Use for | Link |
| --- | --- | --- |

## Keeping the tables current

Do not hand-edit a table when the form will do it. Run **Actions → add-row**, pick the
table, fill the columns, and the workflow writes the row on a throwaway branch, opens a
pull request, and squash-merges it. `scripts/table_row.py` makes the edit; the workflow
only carries it onto `main`.

Editing by hand is allowed and follows the same shape: one row, one pull request, the
columns in the order the header declares them, and `—` for a value you do not have.

## Validation

```bash
python3 -m unittest scripts/test_table_row.py
```

CI runs the same command on every push and every pull request.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the shared rules in
[`Sky-Rocket-Production/.github/docs`](https://github.com/Sky-Rocket-Production/.github/tree/main/docs)
before opening a pull request. Report vulnerabilities privately per
[SECURITY.md](SECURITY.md).

## License

MIT — see [LICENSE](LICENSE). Held by Sky-Rocket-Production.
