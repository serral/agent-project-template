# Plan: Language layers on top of the base template

Status: proposed

## Problem

This template is now the language-neutral base. It has the docs layout, the agent configuration, the secrets scan,
the general pre-commit hooks and CI. It has no language tooling, so every new project must add its own manifest,
linter, formatter, test runner and Dependabot entry by hand. Until 2026-12-16 the template had a Python setup built
in, which made it useless for TypeScript or shell projects.

The goal is one base and three optional layers: Python, TypeScript and shell. A project must be able to use one layer
or a mix (for example Python and shell). A base change must reach every layer without copying files by hand. No
template generator (such as Copier or Cookiecutter) is used: only git and GitHub.

## Proposal

Keep everything in this one repository. `main` is the base. Each layer is a long-lived branch made from `main`:

- `layer/python`
- `layer/typescript`
- `layer/shell`

A layer branch only adds to the base. It never removes or rewrites base lines. Base changes go to `main` first, then
`main` is merged into each layer branch. A mix of layers is a git merge of the layer branches.

```mermaid
flowchart LR
    M["main (base)"] --> P["layer/python"]
    M --> T["layer/typescript"]
    M --> S["layer/shell"]
    P & S --> X["new project: python + shell<br/>(clone, merge, fresh history)"]
```

### Step 1: prepare the base for clean merges

Two layer branches that add lines at the same place in a shared file make a merge conflict. To prevent this, the base
gets one marker comment per layer in each shared file, with a blank line between the markers. Each layer adds its
lines only below its own marker.

| Shared file | Markers |
| --- | --- |
| `.pre-commit-config.yaml` | `# Layer hooks: python`, `# Layer hooks: typescript`, `# Layer hooks: shell` |
| `.github/dependabot.yml` | `# Layer entries: ...` (one per layer) |
| `.github/workflows/lint.yml` | `# Layer jobs: ...` (one per layer) |
| `.gitignore`, `.dockerignore` | `# Layer ignores: ...` |
| `.editorconfig` | `# Layer indent rules: ...` |
| `scripts/setup.sh` | `# Layer setup: ...` |
| `AGENTS.md` | a `## Layer: <name>` section heading for each layer, with "Not in the base." below it |
| `docs/test-layers.md` | layer rows go at the end of the table, one block per layer, in a fixed order |

Also in the base:

- In `lint.yml` and `secrets-scan.yml`, run on pushes to `layer/**` as well as `main`.
- In `README.md`, add a "Creating a project" section with the commands in "Using the layers" below.

### Step 2: the Python layer (`layer/python`)

Restore the Python setup that the base removed. Its files are listed here, because the template history was reset.

```bash
git switch -c layer/python main
```

Create these files:

- `.python-version` with the line `3.13`
- `main.py` with the line `"""Entry point for the CLI and API server. Not written yet."""`
- `pyproject.toml`:

```toml
[project]
name = "ai-agent-project"
version = "0.1.0"
requires-python = ">=3.12"
dependencies = []

[tool.uv]
# Ignore package releases newer than 2 days, so a bad or malicious release has time to be found first.
exclude-newer = "2 days"

[tool.ruff]
line-length = 120

[tool.pytest.ini_options]
testpaths = ["tests"]

[dependency-groups]
dev = [
    "pytest>=9.2.0",
    "ruff>=0.17.7",
]

[tool.ruff.lint]
# INP001: a .py file in a folder without __init__.py. Catches a missing package marker under src/.
extend-select = ["INP"]

[tool.ruff.lint.per-file-ignores]
# Tests, scripts and tools are run directly, not imported as packages.
"tests/**" = ["INP001"]
"scripts/**" = ["INP001"]
"tools/**" = ["INP001"]
```

Then create the lock file:

```bash
uv lock
```

Then add, each below its marker:

- the ruff hooks (`ruff-check` and `ruff-format`, rev v0.17.7) in `.pre-commit-config.yaml`
- the `uv` Dependabot entry
- `__pycache__/`, `*.pyc`, `.ruff_cache/` and `.venv/` in `.gitignore` and `.dockerignore`
- `[*.py]` with 4-space indents in `.editorconfig`
- `uv sync` in `scripts/setup.sh`
- the uv commands and the Python conventions (ruff, `uv add`, `test_*.py`, `INP001`) in `AGENTS.md`
- the "Python lint and format" and "Tests" rows in `docs/test-layers.md`
- the CI test job from `docs/archive/2026-12-15-ci-test-job.md` (`astral-sh/setup-uv` pinned by SHA,
  `uv sync --locked`, `uv run pytest`), added with the first test file
- pre-commit as a uv dev dependency, so local runs use a pinned version (Planned addition P1 in
  `docs/project-layout.md`)

### Step 3: the TypeScript layer (`layer/typescript`)

- `package.json` and `package-lock.json` at the root, with npm as the package manager. The CI tool pins in
  `ci/package.json` stay separate.
- `.node-version` with the Node.js LTS version, and `tsconfig.json` with `"strict": true`.
- Biome for lint and format, with a 120-character line width. It is one tool, as ruff is for Python.
- Vitest for tests.
- A Biome hook in `.pre-commit-config.yaml` (a local hook that runs `npx biome check`).
- An `npm` Dependabot entry for `/`.
- `node_modules/`, `dist/` and `coverage/` in `.gitignore` and `.dockerignore`.
- `npm ci` in `scripts/setup.sh`.
- A CI job: `actions/setup-node` pinned by SHA, `npm ci`, `npx biome ci`, `npm test`.
- npm commands and TypeScript conventions in `AGENTS.md`. Rows in `docs/test-layers.md`.

### Step 4: the shell layer (`layer/shell`)

shellcheck is already in the base, because the base has shell scripts. The shell layer adds:

- an shfmt hook in `.pre-commit-config.yaml` (indent and style rules in `.editorconfig`)
- bats-core tests in `tests/shell/`, and a CI job that runs them
- `scripts/lib/common.sh` with `set -euo pipefail`, logging helpers and the exit codes 0, 1 and 2
- conventions in `AGENTS.md`: zsh for scripts that run on the Mac, bash for scripts that run on remote Linux hosts,
  `whiptail` for menus, and a non-interactive flag on every script that has a menu
- rows in `docs/test-layers.md`

### Step 5: the Dependabot entries for the layer branches

Dependabot reads `.github/dependabot.yml` only from the default branch (`main`). An entry on a layer branch has no
effect. So the layer entries go in `main`, each with `target-branch` set to its layer branch. For example:

```yaml
  - package-ecosystem: uv
    directory: /
    target-branch: layer/python
```

The same file then also exists on each layer branch after the next merge from `main`, where it does nothing.

### Using the layers

One layer:

```bash
git clone --branch layer/python https://github.com/serral/agent-project-template my-project
```

A mix of layers (run in the new clone):

```bash
git merge origin/layer/shell
```

Then start a fresh history, so the new project does not carry the template's commits:

```bash
rm -rf .git && git init -b main && git add -A && git commit -m "Start from agent-project-template"
```

| Step | What it does | Rollback |
| --- | --- | --- |
| `git clone --branch` | Copies the template at the first layer | Delete the folder |
| `git merge` | Adds the second layer | `git merge --abort` (during a conflict) or `git reset --hard ORIG_HEAD` |
| `rm -rf .git` and `git init` | Replaces the template history with one commit | None. Clone again to get the history back |

### Keeping the layers current

After each change on `main`, merge `main` into each layer branch:

```bash
for b in layer/python layer/typescript layer/shell; do git switch "$b" && git merge main || break; done
```

## Alternatives considered

- **Copier, Cookiecutter or another generator.** Rejected: the goal is no extra tool. Copier would bring updates to
  existing projects and handle mixes with templated files, but it adds a dependency and a template language.
- **One GitHub template repository per layer.** Rejected: four repositories to keep in step, and each one needs the
  base merged into it. A mix of layers needs a merge between repositories with no shared history.
- **Layer folders in `main` (`layers/python/` and so on), copied by hand.** Rejected: shared files such as
  `.pre-commit-config.yaml` would need hand edits in every new project, which is easy to get wrong.
- **The GitHub "Use this template" button with "Include all branches".** Not chosen as the main way: as far as I
  know, the new repository gets each branch as a new commit with no shared history, so merging two layers would
  conflict on every file. Not verified.

## Acceptance criteria

- `main` has no language tooling, and its CI passes.
- Each layer branch adds files and adds lines below its own markers only. `git diff main...layer/<name>` shows no
  removed base lines.
- A scratch branch that merges all three layer branches has no merge conflicts, and `pre-commit run --all-files`
  passes on it.
- CI passes on each layer branch, including that layer's test job.
- Dependabot opens update pull requests against each layer branch.
- `README.md` on `main` explains how to create a project with one layer and with a mix.

## Risks

- **Markers that are too close.** Git reports a conflict when two branches change lines next to each other. A blank
  line between markers should be enough. The merge test in the acceptance criteria proves it.
- **Python and TypeScript both want `src/`.** A project with both needs a rule, for example "the second language goes
  in `web/`". Decide this when the first such project starts.
- **Layer branches fall behind `main`.** Nothing enforces the merge from `main`. A CI check could compare each layer
  branch with `main` and fail when `main` has commits that the branch does not have.
- **Existing projects do not get template changes.** A project that started from a fresh history has no link back to
  the template. Template fixes must be copied into it by hand. This is the main thing given up by not using a
  generator.
- **Dependabot `target-branch`.** Security updates go only to the default branch. Version updates for a layer branch
  work only through the `target-branch` entries in `main`.
