# Security Policy

## Supported versions

`fuel` publishes a list, not a library. Only the current `main` is supported.

## Reporting a vulnerability

Do not open a public issue for a vulnerability. Use GitHub's private reporting on this
repository: **Security → Report a vulnerability**. That keeps the report visible only to
the maintainers.

Expect an acknowledgement within 5 business days and an assessment within 10.

## What counts as a vulnerability here

- A row that points at a provider impersonating another one, or a **Get key** link that
  does not go to the provider's own domain.
- A workflow that could be made to write outside `README.md`, or to merge a pull request
  nobody reviewed.
- A leaked credential in the repository, its history, or its workflow logs.

## Do not commit secrets

Never commit credentials, private keys, access tokens, or personal data. This
repository holds no key of its own: a provider key belongs in the environment of
whatever calls it, and the only secret the workflows use is the organisation signing
key, which lives in repository settings.
