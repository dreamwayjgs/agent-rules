---
name: maintain-verification-skill
description: "Upkeep pass for a project's verify-<app> skill and feature map: read each feature from source, drive every feature live, ship only proven corrections. Use when Arch's brief asks for it."
disable-model-invocation: true
---

# Maintain a verification skill

A feature map goes stale when the app changes. This pass brings a `verify-<app>` skill back in line. The unit of rigor is the feature: cover every feature file from source and exercise every feature live.

## Outcome

Pick one and say which:

- **clean** — every feature covered from source and live; nothing to change.
- **changed** — proven corrections to the skill, harness or map.
- **blocked** — coverage could not finish. Say exactly what blocked it.

## Edit scope

Edit only the verification skill's own directory. Never edit product code in this pass. Behavior the map describes that the app no longer has is either doc drift (fix the map) or a product regression (report it; do not paper over it in docs).

## Pass

1. **Locate.** Find the skill (`.agents/skills/verify-*/`, or the path `PROJECT.md` names). None → stop and point at `create-verification-skill`.
2. **Index hygiene.** Read the feature map README and list its sibling files. Fix missing, extra, duplicate or dead entries.
3. **Source read.** For each feature file, in turn: how does this feature work in source today? Note likely drift with `file:line`, and one live recipe. A read-only investigation subagent may do the reading if the harness has one.
4. **Reconcile.** Sweep recent commits for user-facing surfaces missing from the map. Require a concrete source path before calling one missing.
5. **Live pass.** Required even when source looks clean. Follow the skill's own Launch section. Exercise every feature once, and hold three invariants: doctor before the first drive and after any failed drive; evidence captured so far survives every cleanup; nothing a drive started outlives it. A feature you cannot reach is `verified-unreachable` only with the concrete prerequisite and the route you tried.
6. **Triage.** Wrong or missing description → doc drift, fix it. Working behavior the harness cannot drive → harness gap, fix it and re-drive before shipping. App behavior that is broken → product gap: record it for Arch, keep it out of this change.
7. **Ship or stop.** For changed: re-read every changed file, then REVIEW-REQUEST as usual. For clean or blocked: report the outcome and coverage honestly.

Product gaps found in the live pass go into REVIEW-REQUEST under Open questions so Arch can turn them into issues.
