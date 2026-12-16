# Test layers

> Checked against commit `d47f25c` on 2026-12-16. Where this page and the files disagree, the files are right.

Each check proves some things and not others. Run the layers your change needs, and in the pull request say which
ones you ran and which you could not run.

## Short version

For every change:

```bash
pre-commit run --all-files
```

This is the base. A language layer adds its own lint, format and test rows to the table below. On `layer/python`, also
run:

```bash
uv run pytest
```

## The layers

| Layer | Command | What it proves | What it cannot prove | When to run it |
| --- | --- | --- | --- | --- |
| Secrets scan (local) | `pre-commit run gitleaks` (runs on every commit) | The staged change has no secret that a gitleaks rule knows | Secrets in older commits. Secrets in a format no rule matches | Every commit (automatic) |
| File hygiene | `pre-commit run --all-files` | Whitespace, end of file, YAML, JSON and TOML syntax, file size, private keys and merge markers are clean | That a config file means what you intended | Every change |
| Shell lint | `pre-commit run shellcheck --all-files` | Shell scripts have no warning-level shellcheck findings | That a script does the right thing | When you change a `.sh` file |
| Markdown lint | `pre-commit run markdownlint --all-files` | Markdown structure and the 120-character line limit | That the text is correct or current | Every docs change |
| markdownlint version pin | `tools/check-markdownlint-pin.sh` (hook on `ci/package.json` changes, and in `scripts/setup.sh`) | The Homebrew markdownlint and the CI pin in `ci/package.json` are the same version | Drift after a `brew upgrade` until the next run. CI cannot run it (no Homebrew) | After `brew upgrade` and when you change the pin |
| gitleaks version pin | `tools/check-gitleaks-pin.sh` (also runs in CI lint) | The local hook and the CI secrets scan use the same gitleaks version | That the version itself is safe or current | When you change either gitleaks pin |
| CI lint | `.github/workflows/lint.yml` (on push to `main` and on pull requests) | The pre-commit checks and markdownlint pass on GitHub, where `--no-verify` cannot skip them | Tests (the base has no test runner) | Automatic |
| Python lint and format | `uv run ruff check .` and `uv run ruff format --check .` | Code style, common errors, and an `__init__.py` in each `src/` package (`INP001`) | Runtime behavior. Type errors that ruff does not check | Every Python change |
| Tests (Python) | `uv run pytest` | The code under `tests/` behaves as the tests expect | Anything no test covers. Today there are no tests, so pytest exits with code 5 ("no tests ran") | Every code change |
| CI secrets scan | `.github/workflows/secrets-scan.yml` (push, pull request, or a manual run) | The pushed commits have no known secrets. A manual run scans the whole history | Secrets in a format no rule matches | Automatic. Run it by hand after a history rewrite |

## Not covered by any layer

- Code lint, format, type checks and tests. The base has no language tooling. A language layer adds them.
- The Docker image. Nothing builds or runs it.
- Agent quality. `tests/evals/` exists but holds no evaluations yet.
