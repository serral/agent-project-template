# Plans

Plans for work that is not done yet, kept so they survive the session that wrote them.

## Naming

Name each file `YYYY-MM-DD-<topic>.md`, with the date the plan was first written.

## Format

The first three lines of every plan are:

```markdown
# Plan: <title>

Status: <status>
```

The status is one of:

- `Status: proposed`
- `Status: in progress`
- `Status: done`
- `Status: dropped — <why, in one line>`

The body uses these sections, with these exact names. Add other sections between them when the plan needs them.

```markdown
## Problem
## Proposal
## Alternatives considered
## Acceptance criteria
## Risks
```

- **Problem** states the reason for the work, without the solution.
- **Proposal** is the intended change.
- **Alternatives considered** lists the options you did not choose, and why.
- **Acceptance criteria** says what observable state means the work is done.
- **Risks** covers what could go wrong and what the change gives up.

## Rules

- Update the status when it changes.
- Never edit a plan into a different decision. Write a new plan, and link the old and new plans to each other.
- When a plan is done or dropped and no longer guides current work, move it to `docs/archive/`.
