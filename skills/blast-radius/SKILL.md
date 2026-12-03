---
name: blast-radius
description: "Find what a change could break outside the diff and prove the one fact it is safe because of by running real code. Use in review for a change that touches a contract, a shared value, or anything that looks small but is not trusted yet."
disable-model-invocation: true
---

# Blast radius

Find what a change breaks somewhere else, before it ships. Listing callers is not the job; grep does that. The job is the breakage grep does not show.

## Do not trust your own writeup

A blast-radius writeup reads as convincing whether or not it is true. Find the one or two facts the whole thing depends on and prove them by running code.

For each fact the change's safety depends on, get as far down this list as is cheap, and say where it stopped. These are the evidence levels the reviewer role files use.

1. `asserted` — you said so. Worthless on its own.
2. `cited` — a real `file:line`, or the library's own source.
3. `traced` — you walked the failure step by step and it does not reach.
4. `ran` — a script or test that calls the real code and fails loudly if you are wrong.
5. `reproduced` — in the running app.

Level 4 is usually one small script that imports the same code the app ships and calls the exact function you are worried about. It lives in `.scratch/`.

## Steps

1. **Read the change.** The diff, the symbols it adds, changes and deletes, and what it now does differently, including the part the diff does not spell out. Start from the Blast radius line in REVIEW-REQUEST.
2. **Find the one fact it is safe because of.** Most changes that look risky are safe because of a single fact. If it holds, most risky cases clear at once. Spend your time here, not on a long list of maybes.
3. **Look where grep stops.** The source of the library you call, at its pinned version. When things run. The JSON an API returns, a DB column, a wire format, another program reading the same bytes, a feature flag, code three hops downstream, anything that takes outside input.
4. **Be honest about each risk.** A real chance and a real cost. Keep what you confirmed; list what you checked and cleared separately. A search that finds nothing is an answer. Never invent a caller or an API.
5. **Prove the one fact.** Use recorded evidence first. If a cheap local check would confirm or clear a finding, follow your role's Tests policy and the current turn's permissions. Record the command and output, or mark the fact unproven and name the check Bob should run.

## What goes into REVIEW-FEEDBACK

- The one fact, the level you reached, the proof. If unproven, write `unproven`.
- Each confirmed risk as a finding: how it breaks, `file:line`, how likely and how bad.
- Cleared risks under Cleared, with the level.
- The cheapest test that would catch the real bug, as a Should Fix if Bob has not written it.

Do not rerun the full suite and do not edit product code.
