# Changelog

All notable changes to `fuel` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/), and the project
follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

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
