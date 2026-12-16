# Plan: Run pytest in CI

Status: dropped — the base has no test runner. See `docs/plans/2026-12-16-language-layers.md`.

Archived: 2026-12-16

## Problem

CI runs the lint checks and the secrets scan, but not the tests. A pull request can break tests and still pass CI.
The pull request template and `AGENTS.md` both name `uv run pytest`, but nothing on GitHub runs it.

## Proposal

Add a `test` job to `.github/workflows/lint.yml` in the same change that adds the first test file:

1. Check out the repository with `persist-credentials: false`.
2. Install `uv` with `astral-sh/setup-uv`, pinned by commit SHA like the other actions.
3. Run `uv sync --locked`, so CI fails if `uv.lock` is out of date.
4. Run `uv run pytest`.

Then update `docs/test-layers.md` (the "CI lint" row and the "Tests" row) and the "Choosing checks" rule in
`AGENTS.md`, which today says CI does not run pytest.

## Alternatives considered

- **Add the job now.** Rejected: with no test files, pytest exits with code 5, so every push would fail.
- **Add the job now and treat exit code 5 as success.** Rejected: the job would keep passing if all tests were
  deleted later by mistake.
- **A separate `tests.yml` workflow.** Possible, but one workflow file is easier to keep in step while the project is
  small. Move the job out when it needs its own triggers or a test matrix.

## Acceptance criteria

- A pull request with a failing test fails CI.
- The `test` job uses `uv sync --locked` and actions pinned by commit SHA.
- `docs/test-layers.md` and `AGENTS.md` no longer say that CI does not run pytest.

## Risks

- Tests that need network access or API keys will fail in CI. Mark them, and skip them in CI by default.
- `astral-sh/setup-uv` is one more third-party action. Dependabot's `github-actions` entry keeps its pin current.
