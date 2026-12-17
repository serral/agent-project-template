# ai-agent-project

A language-neutral starting layout for an AI agent project. It is set up to work with Claude Code and with other
coding agents that read `AGENTS.md` and `.agents/`.

The project is a scaffold. The folders and config are in place, but there is no application code yet. It is the base
only: it has no language tooling. Python, TypeScript and shell layers are planned. The `layer/python` branch adds the
Python layer: `pyproject.toml`, `uv.lock`, ruff and pytest.

## Layout

| Path | What it holds |
| --- | --- |
| `src/` | Agent code: core loop (`agent/`), tools, model clients, prompts, HTTP API and helpers |
| `tests/` | Unit, integration, tool contract and evaluation tests |
| `data/` | Example data and the knowledge base |
| `docs/` | Project documentation (see below) |
| `scripts/` | Setup and helper scripts that people run |
| `tools/` | Check and automation scripts that CI or agents run |
| `logs/` | Runtime logs. Git ignores the log files |
| `Dockerfile`, `docker-compose.yml` | Container image and local services |
| `main.py` | CLI and API server entry point (Python layer) |
| `pyproject.toml`, `uv.lock` | Python dependencies and tool configuration (Python layer) |

Empty folders hold a `.gitkeep` file so git tracks them. The full tree and the reason for each choice are in
[docs/project-layout.md](docs/project-layout.md).

## Agent configuration

- `AGENTS.md` holds the project instructions for all coding agents. `CLAUDE.md` is a link to it, so Claude Code reads
  the same text. Edit `AGENTS.md`.
- `.agents/` holds the shared `commands/`, `skills/` and `agents/` folders. `.claude/` links to each of them, because
  Claude Code reads only `.claude/`.
- `.claude/settings.json` holds shared Claude Code settings. `.mcp.json` lists the project's MCP servers.
- `settings.local.json` files in `.claude/` and `.agents/` are personal, and git ignores them.

## Setup

You need `git`, `uv`, `pre-commit`, `gitleaks` and `markdownlint-cli`. On macOS:

```bash
brew install uv pre-commit gitleaks markdownlint-cli
```

The gitleaks pre-commit hook builds its own pinned version (v8.30.1). The Homebrew `gitleaks` is for manual scans,
such as `gitleaks dir`. The hook uses Go if it is installed. Otherwise pre-commit downloads the latest Go from go.dev
the first time the hook runs, which needs network access.

After you clone the repository, create the Python environment and install the git hooks:

```bash
scripts/setup.sh
```

The script runs `uv sync` and then `pre-commit install`.

`uv` ignores package releases that are less than 2 days old (`exclude-newer` in `pyproject.toml`). Add dependencies
with `uv add <package>` and commit `uv.lock` with `pyproject.toml`.

On Windows, the links (`CLAUDE.md` and the three in `.claude/`) work only with `core.symlinks=true` and Developer
Mode turned on. Without them, git checks out each link as a small text file.

## Checks before each commit

The pre-commit hook runs these checks on the staged changes:

- `gitleaks` scans for secrets. A failure blocks the commit. `AGENTS.md` says what to do when it fails.
- Standard file checks: trailing spaces, end of file, YAML, JSON and TOML syntax, large files, private keys and merge
  conflict markers.
- `shellcheck` on shell scripts.
- `ruff` and `ruff format` on Python, with a line limit of 120 characters.
- `markdownlint` on Markdown, with a line limit of 120 characters (`.markdownlint.yml`).
- `tools/check-markdownlint-pin.sh` when `ci/package.json` changes: the Homebrew `markdownlint` must match the CI pin.

Run all checks on every file:

```bash
pre-commit run --all-files
```

Never use `git commit --no-verify`. It skips every check, including the secrets scan.

## Personal settings

`.claude/settings.local.json` can turn off Claude Code usage telemetry for this project only:

```json
{
  "env": {
    "DISABLE_TELEMETRY": "1"
  }
}
```

With this setting, Claude Code Remote Control does not work in this project: Remote Control cannot enroll a computer
while `DISABLE_TELEMETRY` is set.

## Language layers

`main` is the language-neutral base. Language tooling lives on three branches in this repository:

| Branch | State |
| --- | --- |
| `layer/python` | uv, `pyproject.toml`, `uv.lock`, ruff and pytest |
| `layer/typescript` | Created, still the same as `main` |
| `layer/shell` | Created, still the same as `main` |

**Why branches:** the base stays usable for any language, and each layer is real, testable code rather than a
description. A layer only adds to the base: its files, plus blocks marked "`<Name> layer`" in shared files.

**How to apply a layer** to a project, made from this template or not, run this slash command there:

```text
/apply-layer python
```

The command (`.agents/commands/apply-layer.md`) fetches the layer's changes (`main...layer/<name>`) without adding
a remote. It first reports a per-file plan with commands and rollbacks, and changes nothing until you approve.
Do not merge a layer branch into a project: that would also bring in the whole base. A project created with "Use
this template" gets `main` only, so the command is how a layer reaches it.

**Keeping layers current:** after each change on `main`, merge `main` into each layer branch. Only `main` updates
the "Checked against commit" lines in the docs, so that line never conflicts.

## Documentation

| File | Content |
| --- | --- |
| [docs/project-layout.md](docs/project-layout.md) | Full folder tree, layout decisions and planned additions |
| [docs/test-layers.md](docs/test-layers.md) | What each check proves and cannot prove, and when to run it |
| [docs/architecture.md](docs/architecture.md) | Architecture (not written yet) |
| [docs/reference/](docs/reference/README.md) | API reference (not written yet) and links to outside docs |
| [docs/plans/](docs/plans/README.md) | Plans for work not done yet |
| [docs/archive/](docs/archive/README.md) | Docs that are no longer current |
| `docs/handoffs/` | Session handoffs. Local only: git ignores the contents |
| [docs/postmortems/](docs/postmortems/README.md) | Write-ups of failures that escaped the checks |
| [SAFETY.md](SAFETY.md) | What the agent can reach, and how to run it safely |
| [SECURITY.md](SECURITY.md) | How to report a vulnerability |
| [LICENSE](LICENSE) | MIT license |

## CI and Dependabot

On GitHub, two workflows repeat the local checks where `--no-verify` cannot skip them:

- `.github/workflows/secrets-scan.yml` runs gitleaks on every push to `main` and on every pull request.
- `.github/workflows/lint.yml` runs the pre-commit checks and markdownlint.

`.github/dependabot.yml` opens weekly update pull requests for GitHub Actions, pre-commit hooks and the CI tool versions
in `ci/`. Nothing merges automatically.

## After you create a project from this template

This repository is a GitHub template. A template copies files exactly and has no placeholders, so do these steps in
each new project:

- [ ] Replace `ai-agent-project` with the project name in `README.md`.
- [ ] Rewrite the top of `README.md` for the new project, and delete this checklist.
- [ ] Fill in `AGENTS.md` (Architecture and Conventions).
- [ ] Run `scripts/setup.sh`. Git hooks are not copied from the template.
- [ ] Check `SECURITY.md`, and turn on private vulnerability reporting in the repository's security settings.
- [ ] Choose the new project's license. Replace `LICENSE`, or change its copyright line.
- [ ] Check `SAFETY.md` against what this project's agent can actually reach.
- [ ] Create `.claude/settings.local.json` if you want personal settings, such as the telemetry opt-out. It is not
      copied, because git ignores it.
- [ ] Check that `CLAUDE.md` and the three links in `.claude/` are links, not text files: `ls -l CLAUDE.md .claude`.
- [ ] Turn on Dependabot alerts and security updates in the new repository's settings, if they are off.

## Not set up yet

`Dockerfile` and `docker-compose.yml` are placeholders. They hold no image or services yet. No language tooling is set
up on `main`: see "Language layers" above.

Personal agent hooks go in `.claude/settings.local.json`, which git ignores.
