# Postmortems

Write-ups of failures: a bug reached a place it should not have (a user, a merged change, a release). The important part
is why the process let it through, not only the fix.

A postmortem looks back at a failure. A plan in `docs/plans/` looks forward at a decision. Keep them separate.

## When to write one

Write a postmortem only when the bug is all three:

- **Subtle:** the cause is not obvious, and a careful engineer would need real time to find it again.
- **Systemic:** it escaped because of a gap in tests, tools or conventions, not a one-off typo.
- **Costly to find again:** it took real debugging time, and would take it again.

## Format

Name each file `NNNN-<topic>.md`, numbered in order (`0001`, `0002`, ...). Use these sections:

```markdown
# NNNN: <title>

## Executive summary
## Timeline
## Root cause
## Why the checks missed it
## Guardrails added
```

The executive summary is one short paragraph that a busy reader can take in within 30 seconds: what broke, the cause in
plain words, why it escaped, and the lesson. Under "Guardrails added", link each test, check or `AGENTS.md` rule that
the postmortem led to.

## Index

| # | Title |
| --- | --- |
