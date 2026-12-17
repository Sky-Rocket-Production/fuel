# Contributing

`fuel` is the list of LLM APIs the project can call, and the tier each one sits on.
Every rule it follows is the shared set in
[`Sky-Rocket-Production/.github/docs`](https://github.com/Sky-Rocket-Production/.github/tree/main/docs);
this file covers only what is specific to this repository.

## What a row has to be

- **Verified.** You called it and it answered. Say which model and when in the pull
  request, not in the table.
- **Worth a key.** A free allowance, a trial long enough to test, or a paid plan whose
  free entry point still lets you start. The `Tier` cell says which, so nobody has to
  guess what they get before signing up.
- **Current.** A provider that stopped answering is removed in its own pull request.

## How to contribute

1. Fork the repository and create a branch from `main`.
2. Add or update one row using the Actions form (**Actions → add-row**). The workflow
   writes the row, opens a pull request, and squash-merges it.
3. To edit the README by hand instead, keep the columns in the order the header
   declares, use `—` for a value you do not have, and change nothing outside the table
   you are editing.
4. Run the tests: `python3 -m unittest scripts/test_table_row.py`.
5. Open a pull request describing the change.

Nothing else belongs in a row: no referral links, no affiliate codes, no key fragments.

## Working on the script

`scripts/table_row.py` is the only source of truth for how a row is written — the
workflows only call it. If a row comes out wrong, fix the script and its tests, never
the README by hand.

## Commit conventions

Commits follow [Conventional Commits](https://www.conventionalcommits.org/) with the
body the shared rules require:

```text
<type>(<optional-scope>): <imperative summary>

Work done
- What changed.

Effect
- The direct effect of the change.

Benefits
- The value or reason for the change.

Files changed
- path/to/file
- path/to/another-file
```

## Code of conduct

Be respectful and constructive. Disagree with the row, not the person who added it.
