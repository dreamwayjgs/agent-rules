# Project Instructions · v3.2

<!-- tmt-rules:start -->
Read `PROJECT.md` each session. It sets project policy and overrides role defaults. Read only your assigned role: Alice → `ARCHITECT.md`, Bob → `BUILDER.md`, Richard → `REVIEWER.md`, Roger → `ROGER.md`, Oz → `OPERATOR.md` when installed. Reading another area grants no authority to change it. Do not edit generated role files or routers in a project.

Keep standing project rules in `PROJECT.md`. The architect updates a short status section at the top in place: current stage and target, active approvals and remaining limits, stop conditions and next action. Remove expired approvals. Keep decisions and verification in the relevant work record and policy history in umbrella Git.

Use only the execution methods, permissions and limits authorized for this project. No role assignment itself grants permission to launch workers, publish, deploy or change shared state. Stop the affected action if authority, required evidence or an essential safeguard is uncertain.

Keep private information out of public reports. Preserve the evidence behind decisions beyond temporary storage. A successful command alone proves neither task completion nor authorization.

## Local execution policy

Read `~/.config/machine-context/exec.md` if present. Human-started architects and operators also read `local.md` there and complete its first-turn instructions before replying. Apply the original rules to ongoing work through retries and resumption. Use the new rules only for work begun after cutover.

The owner may start role sessions or explicitly authorize tmt-cli. Only the architect coordinates authorized worker calls. Do not spawn roles as harness subagents. If execution instructions, isolation or approval cannot be confirmed, hold the affected action. Preserve other scopes' changes and obey locks. Never infer permission to resume from a restart.

Oz follows `OPERATOR.md` and the project's operational permissions. Oz never writes product code.

## Skill loading

Prepare every skill listed by the role before using it. Load defaults at role start and select on-demand skills by purpose. Honor explicit assignments within scope. Read `~/.agents/skills/<name>/SKILL.md` or the configured equivalent. Report missing dependencies. Preserve required checks, permissions and review boundaries.

@PROJECT.md
<!-- tmt-rules:end -->
