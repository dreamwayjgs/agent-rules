---
name: create-verification-skill
description: "Generate a project-local verify-<app> skill that launches the real app, drives a feature the way a user does, and captures evidence. Use when Arch's brief asks for it, or a project has no scripted way to prove UI, CLI or service behavior."
disable-model-invocation: true
---

# Create a verification skill

Generate a project-local skill that lets any agent prove behavior on the real app: launch it, drive a feature as a user would, capture evidence. The reader is an agent that has never seen the app and opens the skill cold, mid-task.

Output path: `.agents/skills/verify-<app>/` in the code repo. Add one line to `PROJECT.md` naming that path, so every role can read it by path whether or not its harness discovers project skills.

## 1. Interview the repo, not the user

Answer these from the codebase. Ask only what you cannot observe.

- **Surface:** what does a user touch? Web UI, CLI, API, library? Pick the primary one and note the rest.
- **Run:** how does it start locally? Prefer the repo's documented dev command. Note ports, env vars, seed data, auth.
- **Drive:** how can an agent interact with it? Existing harnesses first (Playwright specs, expect scripts, curl-able endpoints). Otherwise: plain HTTP for services, a tmux or PTY session for a CLI, a headless browser script run from the shell for web.
- **Observe:** what evidence can be captured? Response bodies, terminal transcripts, logs, exit codes, DB state, screenshots.
- **Isolate:** can two instances run side by side? If not, say so in the skill. Never drive a shared or production instance.

If the checkout does not build or start, fix that first or report it precisely. A skill written against a broken base teaches wrong steps.

## 2. Write the skill

`SKILL.md` with frontmatter (`name: verify-<app>`, a `description` naming the app and surface) and these sections, each grounded in what you found. No placeholders.

- **Launch:** the exact command, and how to tell it is ready. Ready means usable from an empty data dir, migrations and seed included, not that a process answers. Include teardown.
- **Doctor:** one read-only check that answers "is this instance worth driving?" — process up, right build, port owned by us, auth valid.
- **Drive:** real commands, routes and selectors from this repo. Prefer stable handles (route paths, labels, prompt strings) over coordinates.
- **Evidence:** what to capture and where it goes. Exercise the real user path, not internal setters or test-only endpoints. Capture the action and the resulting state. Verify side effects (files, rows, messages). For a dry-run mode, observe what it actually skips.
- **Cleanup:** tear down what the run started. Never kill by process name. Cleanup never removes the evidence.
- **Helpers:** any script the skill ships is executable and its invocation is shown in the body.

Evidence goes to `handoff/evidence/<step>/` when small text, `.scratch/` when large.

## 3. Seed the feature map

`features/README.md` plus one file per user-facing feature (start with the top 3-5, from routes, commands or docs). Each file has four sections: `Sub-features`, `How to get to it (user POV)`, `Driving it`, `Gotchas`. If seed data lacks a precondition, the journey reports a failure and the reason goes under `Gotchas`. Never weaken a journey to make it pass.

## 4. Prove it before handing over

Run the skill's own instructions once, end to end: launch, doctor, drive ONE mapped feature, capture evidence, clean up. Confirm the evidence still exists after cleanup. Run cleanup after every failed attempt too. A generated skill that was never executed is a draft, not a deliverable. If you proved it against a stand-in for the real target, list every setup step the stand-in did that the target will not.

## 5. Report

In REVIEW-REQUEST: the skill path, the feature you drove, the evidence path, and what stays unproven. Ask the Project Owner to read the feature map once: a wrong map produces convincing evidence of the wrong thing.

Upkeep is the `maintain-verification-skill` skill.
