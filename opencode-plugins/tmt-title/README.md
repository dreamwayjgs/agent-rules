# tmt-title (OpenCode V2 plugin)

OpenCode's hidden `title` agent makes one model call per session (no config switch; on providers without a small model it uses the role's primary model). For sessions started by tmt (first user message begins with `TMT turn: root=`), this plugin sets the title from the prompt text (`tmt: <first 70 chars>`), so that call is skipped. Other sessions (TUI, plain `opencode run`) keep default titles. Measured 2026-10-22 (tmt-cli `b30afa4`, `docs/runtimes.md`).

Install (machines that run OpenCode workers under tmt):
- Copy `index.js` and `package.json` to `~/.config/opencode/plugins/tmt-title/` (Windows: `$HOME\.config\opencode\plugins\tmt-title\`).
- Add `"./plugins/tmt-title"` to `plugins` in `~/.config/opencode/opencode.json`.
- Restart the background service (`opencode serve --service`) last, as in `opencode-v2-migration.md` step 4.
