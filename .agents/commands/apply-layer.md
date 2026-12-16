---
description: Assess, then apply with approval, a language layer (python, typescript, shell) from agent-project-template
argument-hint: <python|typescript|shell>
---

# Apply a language layer from agent-project-template

Layer requested: `$ARGUMENTS`. It must be one of `python`, `typescript` or `shell`. If it is empty or anything
else, stop and ask which layer.

INVESTIGATE AND REPORT FIRST. Do not change any file, branch, config or remote in this project until the user
approves a plan. The one allowed write before approval is the fetch in step 2. It stores git objects only and
adds no remote.

## Background

The public repository `serral/agent-project-template` has a language-neutral base on `main`. Each language layer
is a branch, `layer/<name>`, made from `main`, that only adds to the base. The layer is the diff
`main...layer/<name>` (all of the layer's commits, not one fixed commit). Each layer's lines in shared files are
marked with a "`<Name> layer`" comment, or sit below a `# Layer ...: <name>` marker.

This project may or may not have been created from the template. If it shares no history with the template, apply
only the layer's changes. Never merge the layer branch: that would also bring in the whole base and conflict on
every shared file.

## Investigate (read-only)

1. Run `git status` and `git branch --show-current`. Report them, and note whether the tree is clean.
2. Fetch both branches without adding a remote:
   `git fetch https://github.com/serral/agent-project-template.git main layer/$ARGUMENTS`
   Then note the two fetched commit IDs from `FETCH_HEAD`.
3. Read the layer: `git log --oneline <main-sha>..<layer-sha>` and `git diff <main-sha>...<layer-sha>`.
4. Decide whether this project is based on the template: does it contain the template's base files, such as
   `AGENTS.md` with the "Never skip a failing secrets scan" section, `tools/check-gitleaks-pin.sh` and
   `docs/test-layers.md`? Report which base files exist and which are missing.
5. For each file in the layer diff: is it new here, does it apply cleanly, or would it conflict? Use
   `git apply --check --3way` on the diff, or `git merge-tree`. Do not apply anything.
6. List what this project already has for this language. For python: pyproject, requirements, setup.py, poetry,
   pip-tools or a venv tool other than uv. For typescript: package.json, a lock file, ESLint, Prettier, Jest or
   another test runner. For shell: shfmt, bats or other test scripts. Note anything the layer would duplicate or
   contradict.
7. Check the local tools. For python: `uv --version`. For typescript: `node --version` and `npm --version`. For
   shell: `shfmt --version` and `bats --version`. For all layers: `pre-commit --version`.
8. If another layer was applied before, check whether the new layer's lines would collide with it in shared files.

## Report, then stop

Give a table with the columns Ref / Current / Suggestion / Pros / Cons / Recommendation / Reason, one row per file
or decision. Cover:

- per file: new file, clean apply, or conflict, and how to resolve it (keep the project's lines, add the layer's
  block)
- the project name that should replace the placeholder `ai-agent-project`
- text that names a template branch ("this branch (`layer/...`)") and needs rewording
- files the layer touches that this project does not have: create them, or skip them
- base parts the layer depends on that are missing (for example `.pre-commit-config.yaml`): add them, or skip them
- the overall approach: apply the diff with `git apply --3way`, cherry-pick the layer's commits, apply by hand, or
  do not adopt the layer

Then list the exact commands to run, in order, each with its rollback. Wait for the user's approval by row number.
Do not create a branch, add a remote, apply, edit files, commit or push before approval.

## After approval

- Work on a new branch: `git switch -c add-$ARGUMENTS-layer`.
- Apply only the approved rows. Show each conflict resolution before you continue.
- Run the layer's checks. For python: `uv lock`, `uv sync`, `uv run ruff check .`, `uv run ruff format --check .`.
  For typescript: `npm install`, `npx biome check .`, `npx tsc --noEmit`, `npm test`. For shell: `shfmt -d .`,
  `bats tests/shell`. Then, if pre-commit is set up: `pre-commit run --all-files`. A test runner with no tests
  yet (pytest exits 5) is fine.
- Commit only when the user asks. No AI attribution lines in commits. Never use `--no-verify`. Do not push.
- Report only the commands you actually ran, and say which checks you could not run.

Rollback: `git apply --3way` leaves conflict markers. Undo them with `git checkout -- <file>` or
`git switch - && git branch -D add-$ARGUMENTS-layer`.
