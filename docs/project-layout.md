# AI agent project layout (base)

> Checked against commit `36b8c56` on 2026-12-17. Where this page and the files disagree, the files are right.

## Layout

```text
ai-agent-project/
├── AGENTS.md                  # Project memory, architecture and conventions (source of truth)
├── CLAUDE.md -> AGENTS.md     # Symlink, so Claude Code reads the same text
├── .agents/                   # Shared agent harness configuration (source of truth)
│   ├── settings.json          # For tools that read .agents/ (Claude Code does not)
│   ├── settings.local.json    # Personal, git-ignored
│   ├── commands/
│   ├── skills/
│   ├── agents/
│   └── plugins/
├── .claude/                   # Claude Code reads only this folder
│   ├── settings.json          # Shared Claude Code settings
│   ├── settings.local.json    # Personal, git-ignored (for example env: DISABLE_TELEMETRY)
│   ├── commands -> ../.agents/commands
│   ├── skills   -> ../.agents/skills
│   └── agents   -> ../.agents/agents
├── .github/
│   ├── dependabot.yml         # Weekly update pull requests
│   ├── pull_request_template.md
│   └── workflows/
│       ├── lint.yml           # pre-commit checks and markdownlint in CI
│       └── secrets-scan.yml   # gitleaks in CI
├── ci/                        # CI tool pins: requirements.txt (pre-commit), package.json and package-lock.json (markdownlint-cli)
├── .mcp.json                  # Project MCP servers (Claude Code reads this location)
├── src/
│   ├── agent/                 # Core loop, executor, state and memory
│   ├── tools/                 # Agent tool definitions (search, APIs, etc.)
│   ├── models/                # LLM and embedding client wrappers
│   ├── prompts/               # System and agent prompt templates
│   ├── api/                   # HTTP routes and schemas
│   └── utils/                 # Config parsing, logging and helpers
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── tools/                 # Tool execution and contract tests
│   └── evals/                 # Trajectory and output evaluations
├── data/
│   ├── examples.json
│   └── knowledge_base/
├── docs/
│   ├── architecture.md
│   ├── archive/               # Docs no longer current. Agents do not follow them unless asked
│   │   └── 2026-12-15-ci-test-job.md
│   ├── handoffs/              # Session handoffs. Contents git-ignored, local only
│   ├── postmortems/           # Failures that escaped the checks: NNNN-<topic>.md
│   ├── plans/                 # Plans for work not done yet: YYYY-MM-DD-<topic>.md with a status line
│   ├── reference/             # Stable facts (API, config, formats) and links to outside docs
│   │   └── api-reference.md
│   ├── project-layout.md      # This file
│   └── test-layers.md         # What each check proves and cannot prove
├── scripts/                   # Setup and helper scripts that people run
│   └── setup.sh
├── tools/                     # Check and automation scripts that CI or agents run
│   ├── check-gitleaks-pin.sh  # Local hook and CI use the same gitleaks version
│   └── check-markdownlint-pin.sh  # Homebrew markdownlint and the CI pin are the same version
├── logs/
│   └── .gitkeep               # Log files are git-ignored, this file is kept
├── Dockerfile
├── .dockerignore              # Keeps .env, .git and local files out of the image
├── docker-compose.yml         # Placeholder (services: {}). For local DB, Redis and vector store services
├── .env.example
├── .editorconfig              # What editors write: UTF-8, LF, final newline, indents
├── .gitattributes             # LF line endings for all text files
├── .gitignore
├── SAFETY.md                  # What the agent can reach, and how to run it safely
├── SECURITY.md                # How to report a vulnerability
├── LICENSE                    # MIT
├── .gitleaks.toml             # gitleaks default rules, no path allowlist
├── .gitleaksignore            # One reviewed false positive per line
├── .markdownlint.yml          # Markdown lint rules
├── .pre-commit-config.yaml    # gitleaks, hygiene, shellcheck and markdownlint hooks
└── README.md
```

Empty folders hold a .gitkeep file so git tracks them.

## Decisions

| Ref | Item | Decision |
| --- | --- | --- |
| 1 | Settings folders | Keep both. `.claude/settings*.json` for Claude Code, `.agents/settings*.json` for tools that read `.agents/`. Claude Code ignores `.agents/settings*.json`. |
| 2 | Memory file | `AGENTS.md` holds the content. `CLAUDE.md` is a symlink to it, so Claude Code and `AGENTS.md` tools read the same text. |
| 3 | Commands, skills, agents | Keep them in `.agents/`. Link them into `.claude/` so Claude Code finds them. `plugins/` gets no link: Claude Code installs plugins through settings and marketplaces, not a project folder. |
| 4 | Personal settings | Both `settings.local.json` files are git-ignored. |
| 5 | First draft | The layout started as a draft from an AI assistant. Its leftover chat text and formatting were removed. |
| 6 | `.mcp.json` | Kept at the root. |
| 7 | Dependencies | `pyproject.toml` instead of `requirements.txt`. |
| 8 | Logs | `logs/*` git-ignored, `logs/.gitkeep` kept. |
| 9 | Markdown lint | `.markdownlint.yml`: 120-character lines (code blocks and tables exempt), `MD025` and `MD041` off. Without it, markdownlint uses its 80-character default. |
| 10 | Pre-commit hooks | `.pre-commit-config.yaml`: gitleaks v8.30.1, pre-commit-hooks v6.0.0, shellcheck v0.11.0.1, ruff v0.17.7 and the Homebrew `markdownlint`. Run `pre-commit install` once per clone. |
| 11 | Secrets scan | `.gitleaks.toml` extends the default rules. False positives go in `.gitleaksignore` by fingerprint, never by path. The rules for a failing scan are in `AGENTS.md`. |
| 12 | Ignored files | `.gitignore` also covers macOS files (`.DS_Store`, `._*`), editor swap files, Python caches (`__pycache__/`, `.ruff_cache/`, `.venv/`), `ci/node_modules/` and session handoffs (`docs/handoffs/*`, except `.gitkeep`). |
| 13 | CI workflows | `lint.yml` and `secrets-scan.yml`, with actions pinned by commit SHA. The pre-commit hook checks only staged changes. CI checks every pushed commit, and a manual run scans the whole history. |
| 14 | Dependabot | `.github/dependabot.yml` with weekly checks for `github-actions`, `pre-commit`, `uv` (root), `pip` (`ci/`) and `npm` (`ci/`), each with a 7-day cooldown. |
| 15 | GitHub template | The repository is `serral/agent-project-template` on GitHub, marked as a template. A template copies files only, not settings, so the README lists the steps for each new project. |
| 16 | Ideas from cognee | Adopted from `topoteretes/cognee` (reviewed 2026-12-15): `.dockerignore`, ruff in pre-commit, `uv` with `uv.lock` and a 2-day `exclude-newer`, "Repository layout" and "Common commands" in `AGENTS.md`, `SECURITY.md`, `.gitattributes`, a pull request template and `pytest` `testpaths`. Dependabot reads `uv.lock` through the `uv` ecosystem. |
| 17 | Scripts and tools | `scripts/` holds scripts that people run, such as `setup.sh`. `tools/` holds check and automation scripts that CI or agents run, as in cognee. ruff rule `INP001` flags a `.py` file under `src/` without `__init__.py`. Tests, scripts and tools are exempt. |
| 18 | Ideas from openrig | Adopted from `mvschwarz/openrig` (reviewed 2026-12-15): a "Checked against commit" line under each doc title, `docs/test-layers.md` (what each check proves and cannot prove), a pull request prompt to name the checks run and not run, and Dependabot commit prefixes (`ci`, `deps`) with at most 5 open pull requests per entry. |
| 19 | Docs folders | `docs/plans/` (dated files with a status line), `docs/archive/` (not current, agents do not follow it), `docs/reference/` (stable facts and outside links, not copies; holds `api-reference.md`) and `docs/handoffs/` (contents git-ignored and kept out of Docker images, because handoffs hold paths and environment details). Folder names are lowercase. |
| 20 | Ideas from deepseek-harness | Adopted from `deepseek-ai/deepseek-harness` (reviewed 2026-12-15): a fixed plan format (Problem, Proposal, Alternatives considered, Acceptance criteria, Risks) with `Status: dropped — <why>`, plans replaced rather than rewritten, frozen archive with an `Archived:` date line, `.editorconfig`, `SAFETY.md`, a "Choosing checks" rule in `AGENTS.md`, and `docs/postmortems/`. Not adopted: their per-class note folders, hash-checked archive and translated copies. |
| 21 | Review fixes | From two outside reviews (2026-12-15): `tools/check-gitleaks-pin.sh` keeps the hook and CI gitleaks versions equal and runs in CI lint, `scripts/setup.sh` runs `uv sync` and `pre-commit install`, `.python-version` pins 3.13, `.gitattributes` sets LF for all text files, and placeholder files say they are placeholders. The CI test job waited for the first test (`docs/archive/2026-12-15-ci-test-job.md`). |
| 22 | Docs root | The root of `docs/` holds only entry-point docs that every contributor reads: `architecture.md`, `project-layout.md` and `test-layers.md`. Every other doc goes in the folder for its kind. `AGENTS.md` states the rule. |
| 23 | Template name | The template is `agent-project-template` (renamed from `projectsInit` on 2026-12-15). The placeholder project name `ai-agent-project` stays different, so a new project can replace it with one find-and-replace. |
| 24 | Base only | On 2026-12-16 the template became language-neutral. The Python layer was removed: `pyproject.toml`, `uv.lock`, `.python-version`, `main.py`, the ruff hook, the `uv` Dependabot entry, `uv sync` in `setup.sh` and the Python ignore lines. Rows 7, 10, 12, 14, 16, 17 and 21 describe that Python setup. A local-only, git-ignored plan in `docs/plans/` holds the Python file contents and the design for the Python, TypeScript and shell layers. |
| 25 | markdownlint pin | `tools/check-markdownlint-pin.sh` compares the Homebrew `markdownlint` with the pin in `ci/package.json`. It runs as a local pre-commit hook when `ci/package.json` or `.pre-commit-config.yaml` changes, and from `scripts/setup.sh`. CI skips it, because the runner has no Homebrew. A `brew upgrade` alone does not trigger it. |
| 26 | License | MIT, in `LICENSE`. Without a license, a public template gives nobody the right to use it. |
| 27 | katex override | `ci/package.json` forces `katex` to `^0.18.2` (advisory GHSA-238p-pmpm-9mq7). markdownlint-cli pulls it in through `micromark-extension-math`, whose `^0.16.0` range cannot reach the fix, so Dependabot could not update it. markdownlint was tested with the override. Remove the override when the parent range allows 0.18.2. |
| 28 | History reset | On 2026-12-16 the git history was squashed to a fresh start before the repository went public. Older commits held local paths and a personal setup note. |
| 29 | Layer branches | `layer/python`, `layer/typescript` and `layer/shell` hold the language layers; `main` stays the base. Layers reach projects through `/apply-layer <name>`, which applies `main...layer/<name>`, not through a merge. The planned layer markers in shared files were not added: each layer marks its blocks with a "`<Name> layer`" comment instead. Only `main` updates the "Checked against commit" lines. |

## Planned additions

These are planned but not in the project yet.

| Ref | Item | When | What to add |
| --- | --- | --- | --- |
| P1 | Local pre-commit version | With the Python layer | Pin pre-commit for local runs too. Today Homebrew's pre-commit is unpinned and CI pins 4.7.0 in `ci/requirements.txt`. It belongs to the Python layer. |

## Commands to create the links

Run from the project root.

```bash
ln -s AGENTS.md CLAUDE.md
```

```bash
mkdir -p .claude
```

```bash
ln -s ../.agents/commands .claude/commands
```

```bash
ln -s ../.agents/skills .claude/skills
```

```bash
ln -s ../.agents/agents .claude/agents
```

| Step | What it does | Rollback |
| --- | --- | --- |
| 1 | Makes `CLAUDE.md` point to `AGENTS.md` | `rm CLAUDE.md` |
| 2 | Creates `.claude/` if missing | `rmdir .claude` (only if empty) |
| 3-5 | Links each `.agents/` folder into `.claude/` | `rm .claude/<name>` (removes the link, not the target) |

Link targets are relative (`../.agents/...`), so they still work after a clone or a move of the project folder.

## Ignored files

See `.gitignore`. It covers personal agent settings, logs, `.env` and `.env.*` (but not `.env.example`), macOS and
editor files, `ci/node_modules/` and session handoffs in `docs/handoffs/`. `.dockerignore` repeats the ones that must
stay out of a Docker image.

## Caveats

- Git stores symlinks as links. On Windows, a clone needs `core.symlinks=true` and Developer Mode,
  or the links become plain text files.
- Not verified: whether a given `.agents/`-based tool reads `.agents/settings.json`. Check each tool you plan to use.
- Settings cannot contain comments. Both `settings*.json` files must stay plain JSON.
