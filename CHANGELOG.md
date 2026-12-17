# Changelog

All notable changes to `fuel` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/), and the project
follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `scripts/codespaces-usage.sh` gains `seed` for prior usage and `publish` for the
  aggregate report that beacon renders.
- `scripts/codespaces-usage.sh`, which tracks core-hours per session and writes an
  aggregate JSON report for the beacon dashboard.
- `scripts/codespaces-connect.sh`, which starts a Codespace, prepares the model,
  forwards its API port, and stops it on exit.
- `.devcontainer/devcontainer.json`, which runs the setup on Codespace start and
  keeps port `11434` private.
- `scripts/codespaces-session.sh`, which runs one command and then stops the
  Codespace so active core-hours end even when the terminal is left open.
- The Codespaces guide now covers model usage, the OpenAI-compatible endpoint and
  common failures.
- `scripts/setup-codespaces.sh` and `docs/codespaces-local-model.md` for a standalone
  GitHub Codespaces local model setup with its own cache outside the repository;
  defaults to `qwen3.5:4b` on 4-core/16 GB and rejects 13 GB models that exhaust RAM.
- CI now checks the Codespaces scripts syntax and usage errors.
- `.github/workflows/ci.yml`, which runs the script tests on every push and pull
  request.
- A link to the shared organisation rules in the README, as the rules require.

### Changed

- The repository is now `Sky-Rocket-Production/fuel`, a module of the organisation,
  declared as **Documentation or content** and **Automation or CI**.
- The row workflows follow the organisation automation shape: a GitHub App token, the
  organisation signing key, a throwaway branch, a pull request, and a squash merge.
  They previously pushed straight to `main`, which the branch rule refuses.
- `assets/` removed. Branding lives once in
  [`Sky-Rocket-Production/.github/assets`](https://github.com/Sky-Rocket-Production/.github/tree/main/assets),
  and no module carries artwork of its own.
- `LICENSE` is now held by Sky-Rocket-Production.

### Fixed

- The row workflows used a secret name (`SSH_SIGNING_KEY`) that does not exist in this
  organisation, and committed as a bot identity that is not a member of it.

## [0.1.0] - 2026-11-29

### Added

- Initial release: README quick start and empty tables for manual entry.
