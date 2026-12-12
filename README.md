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

## Setup & services in use

<!-- table:setup -->

| Component | Role | Config / Path | Port |
| --- | --- | --- | --- |

## BYOK (Bring Your Own Key)

<!-- table:byok -->

| Provider | Base URL | Tier | Get key |
| --- | --- | --- | --- |
| Kenari | https://kenari.id/v1 | Free models; daily and per-minute limits | [→](https://kenari.id/code/KNR-3JNWYE) |
| APINex | https://api.apinex.bond/v1 | Free tier: 25M tokens/day | [→](https://apinex.bond/?ref=GKSX2DP6) |
| UnoRouter | https://api.unorouter.com/v1 | Free, 1 RPM per model | [→](https://unorouter.com/register?aff=yosU) |
| Plugsky | https://plugsky.com/v1 | Free, 500 req/day | [→](https://plugsky.com/?ref=PLEED6D75C) |
| Novita AI | https://api.novita.ai/openai/v1 | Free, credit-based; 60 RPM | [→](https://novita.ai/?ref=zgvjodl&utm_source=affiliate) |
| GonkaBroker | https://proxy.gonkabroker.com/v1 | Free, 1M/month ~6 RPM | [→](https://gonkabroker.com/?ref=95VCQSUJ) |
| Free AI | https://api.free.ai | Free account: 30K tokens/day | [→](https://free.ai/?ref=mxyXf59AY6I) |
| CentAI | https://api.cent-ai.dev/v1 | One-time free signup credit: $0.10 (up to $1 for first 100 accounts) | [→](https://cent-ai.dev/r/2J35XQ) |
| BlazeAPI | https://api.blazeapi.org/paid/v1 | Free, 200K tokens/day | [→](https://blazeapi.org/signup?ref=LJQHGRYA) |
| BeatAPI | https://api.beatapi.io/v1 | Free, 1 req/min | [→](https://beatapi.io/sign-up?aff=9c5L) |
| BazaarLink | https://bazaarlink.ai/api/v1 | Free, 10 RPM 50/day | [→](https://bazaarlink.ai/r/IU6VUcC-u4YxlzWL) |
| B.AI | https://api.b.ai/v1 | Free, 1M tokens promo | [→](https://chat.b.ai/chat?invite_code=47GVHF) |
| Api.Airforce | https://api.airforce/v1 | Free, 1 RPM 1K/day | [→](https://api.airforce/signup?ref=fPP4J9oJjnjJJyBM) |
| Agnes AI | https://apihub.agnes-ai.com/v1 | Free models; rate limits apply | [→](https://app.agnes-ai.com/referral/BPIX9M) |
| MegaNova AI | https://api.meganova.ai/v1 | Free, 550 messages/day; higher quota after $1 deposit | [→](https://console.meganova.ai/register?referral=03a298b0) |
| Alibaba Model Studio | https://dashscope-intl.aliyuncs.com/compatible-mode/v1 | Free, ~1M tokens/model for 90 days | [→](https://www.alibabacloud.com/campaign/benefits?referral_code=A92W2U) |
| CodexFosta | https://codex.fosta.app/v1 | Free daily spins; at least 4/day, reset daily | [→](https://t.me/mmo_api_codex_bot?start=ref5559704154) |
| BansosGratis | https://bansos.gratis/v1 | Free, 500M tokens/week; 20 RPM | [→](https://t.me/bansosgratis_bot?start=ref_5559704154) |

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
