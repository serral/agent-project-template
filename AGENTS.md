# Project memory

## Repository layout

- `src/agent/` - core loop, executor, state and memory.
- `src/tools/` - tool definitions the agent can call.
- `src/models/` - LLM and embedding client wrappers.
- `src/prompts/` - system and agent prompt templates.
- `src/api/` - HTTP routes and schemas.
- `src/utils/` - config parsing, logging and helpers.
- `tests/` - `unit/`, `integration/`, `tools/` (tool contract tests) and `evals/` (trajectory and output evaluations).
- `data/` - example data and the knowledge base.
- `docs/` - project documentation. `docs/project-layout.md` explains each folder and decision. Keep only entry-point
  docs at the root of `docs/` (architecture, layout, test layers). Put every other doc in the folder for its kind.
  - `docs/plans/` - plans for work not done yet. See its README for naming and status lines.
  - `docs/reference/` - stable facts: API, configuration, file formats. Links to outside docs, not copies.
  - `docs/archive/` - docs that are no longer current. Do not follow them unless the user asks.
  - `docs/handoffs/` - session handoffs. Git ignores the contents, so they stay on this machine.
  - `docs/postmortems/` - write-ups of failures that escaped the checks. See its README for when to write one.
- `scripts/` - setup and helper scripts that people run.
- `tools/` - check and automation scripts that CI or agents run.
- `ci/` - version pins for the tools CI installs. Not scripts.
- `.agents/` - shared commands, skills and agents. `.claude/` links to them. Edit the files in `.agents/`.

## Common commands

Run these from the repository root.

```bash
scripts/setup.sh
pre-commit run --all-files
```

This is the language-neutral base. The language layers live on the branches `layer/python`, `layer/typescript` and
`layer/shell`. Apply one to a project with `/apply-layer <name>`. See "Language layers" in `README.md`.

### Choosing checks

- Run the narrowest check that would fail for your change. `docs/test-layers.md` says what each check proves.
- Report only the commands you actually ran, and say which checks you could not run.
- Do not run the full suite by default. CI runs the lint and secrets checks on each push. The base has no test runner.

## Architecture

Not written yet. See `docs/architecture.md`.

## Conventions

- Lines are at most 120 characters, in code and in Markdown.
- Tests go under `tests/`. A language layer sets the file naming and the test runner.
- Commit a dependency manifest and its lock file together.
- Check scripts exit 0 when clean, 1 when they find problems, and 2 when they cannot run (bad arguments, missing setup).

## Layer: Python

This branch (`layer/python`) adds the Python layer. Run these from the repository root:

```bash
uv sync
uv run pytest
uv run ruff check .
uv run ruff format .
```

- Python code passes `ruff check` and `ruff format`, with a line limit of 120 characters.
- Add dependencies with `uv add <package>`, so `pyproject.toml` and `uv.lock` change together. Commit both.
- Test files are named `test_*.py`. CI does not run pytest yet: the test job is added with the first test file.
- Every Python package folder under `src/` has an `__init__.py`. ruff rule `INP001` checks this.

## Never skip a failing secrets scan

The `gitleaks` pre-commit hook is a gate, not a lint warning. It scans staged changes only, so a finding is almost
certainly in your own change. When it fails, work this ladder in order:

1. **Fix the cause.** Most findings are a real anti-pattern even when the value is fake. For example, a password on a
   command line is visible to any process through `ps`. Change the code, not the scanner.
2. **If it is a real false positive**, add its fingerprint to `.gitleaksignore`, with a comment that says what you
   reviewed and why it is safe. The fingerprint form is `<file>:<rule>:<line>` for the pre-commit scan and
   `<commit>:<file>:<rule>:<line>` for a history scan.
3. **Never use `[allowlist].paths`** in `.gitleaks.toml` to silence a finding. It hides a whole file from every rule.
4. **Never use `git commit --no-verify`.** It skips every hook, not just the one that failed.
5. **If none of these fit, stop and ask the user.** Approval is per instance. It is not implied by urgency, by a value
   that looks fake, or by an earlier approval.

An approved skip must leave a trace: a `.gitleaksignore` entry with a comment, or a line in the commit message that
says what was skipped, why, and that the user approved it.
