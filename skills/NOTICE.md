# Local skills

Skills in this folder are copied to `~/.agents/skills/` by the build
(`build-claude-md.sh`, `build-rules.ps1`).

They are adapted from pstack (https://github.com/cursor/plugins/tree/main/pstack,
commit 43fc4fd50d73f4f32cca95cf8563a4c7b24b80c9), MIT License, Copyright (c) 2026
Lauren Tan. The license text is in `LICENSE-pstack`. `show-me-your-work/scripts/log.sh`
is copied unchanged.

What changed from the originals: Cursor tool names, subagent fan-out, model
selection and PR steps are removed; output paths and hand-offs follow the
three-man-team role files (`handoff/`, `.scratch/`, REVIEW-REQUEST).

Skills taken unchanged from pstack are not here; they are pinned in
`agent-skills.txt`.
