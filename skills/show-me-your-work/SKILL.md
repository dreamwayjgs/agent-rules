---
name: show-me-your-work
description: "Keep a decision trail for unattended or long runs: a TSV with one row per decision (what, why, evidence, result) that reviewers read with the result. Use in headless runs, or when Arch's brief asks for a trail."
disable-model-invocation: true
---

# Show me your work

Keep one log per Step: `handoff/evidence/<step>/decisions.tsv`. It is removed with the rest of the Step's evidence when Arch tidies handoff, so it does not grow.

## Format

TSV, one row per decision. Cells stay single-line. Evidence is a pointer, never a paragraph.

- **ts** — ISO8601 timestamp.
- **phase** — the phase or workstream.
- **decision** — what was chosen or done, one line.
- **why** — the reason in plain words.
- **evidence** — commit SHA, `file:line`, or an artifact path.
- **result** — the outcome: `tests green`, `reverted`, `INCONCLUSIVE`, `open`.

Use the helper: `~/.agents/skills/show-me-your-work/scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>`. It stamps `ts`, writes the header on first use, strips tabs and newlines, and quotes a cell that starts with `=`, `+`, `-` or `@`.

## What to log

Decision points, not every action: a fork chosen, a unit finished with its check result, a pivot or revert and what triggered it, a blocker, a step skipped and why. Skip the trivial.

Write each row the way you would tell a teammate. Plain words, concrete actions.

## Rules

- Append-only. A wrong call gets a new row that supersedes it. Never edit or delete a row.
- A new session that adds to an existing log starts with a row of phase `start` naming the session.
- Before handing off, walk your rows: each maps to something you did, and each evidence pointer resolves. A fork or abandoned approach that shaped the work but is not logged is a gap; add it.

## Reviewers

Read the log top to bottom with REVIEW-REQUEST. Spot-check a few evidence pointers. Flag rows with weak or missing evidence, checks claimed without proof, and choices that paper over a symptom. `column -s$'\t' -t decisions.tsv` renders it in a terminal.
