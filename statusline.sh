#!/bin/bash
# statusLine for Claude Code — bash+jq port of statusline.ps1
# Segments: [caveman badge] | model | dir | Ctx:<used>/<limit>
# Registered in settings.json:
#   "statusLine": { "type": "command", "command": "bash /path/to/statusline.sh" }

ESC=$'\033'
RESET="${ESC}[0m"
DIM="${ESC}[2m"

# --- Read stdin JSON (session/context/cwd info) ---
raw="$(cat)"
[ -z "$raw" ] && raw="{}"

j() { printf '%s' "$raw" | jq -r "$1" 2>/dev/null; }

# --- Caveman badge (preserved: keep as first segment if script present, else omit) ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAVEMAN_SCRIPT="$SCRIPT_DIR/hooks/caveman-statusline.sh"
caveman_badge=""
if [ -f "$CAVEMAN_SCRIPT" ]; then
  caveman_badge="$(bash "$CAVEMAN_SCRIPT" 2>/dev/null)"
fi

# --- Current working directory (prefer workspace.current_dir, then cwd) ---
cwd="$(j '.workspace.current_dir // .cwd // empty')"
[ -z "$cwd" ] && cwd="$PWD"
dir_name="$(basename "$cwd")"
[ -z "$dir_name" ] && dir_name="$cwd"

# --- Context usage: used tokens / auto-compact window ---
# The stdin JSON has no auto-compact window field (context_window_size is the
# model max, e.g. 1M). Read modelSettings[<model.id>].autoCompactWindow (written
# by /config); when absent, Claude Code's built-in default is 400000.
CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
mid="$(j '.model.id // empty')"
CTX_LIMIT=""
[ -n "$mid" ] && [ -f "$CFG" ] && CTX_LIMIT="$(jq -r --arg m "$mid" '.modelSettings[$m].autoCompactWindow // empty' "$CFG" 2>/dev/null)"
[ -z "$CTX_LIMIT" ] && CTX_LIMIT=400000

tokens="$(j '.context_window.total_input_tokens // empty')"
if [ -z "$tokens" ]; then
  # Fallback: compute from transcript_path jsonl (last usage-bearing message).
  tp="$(j '.transcript_path // empty')"
  if [ -n "$tp" ] && [ -f "$tp" ]; then
    tokens="$(tail -n 400 "$tp" 2>/dev/null | jq -rs '
      [ .[] | .message.usage | select(.input_tokens != null)
        | (.input_tokens + (.cache_read_input_tokens // 0) + (.cache_creation_input_tokens // 0)) ]
      | last // empty' 2>/dev/null)"
  fi
fi

# 70718 -> 71K, 1234567 -> 1.2M
fmt_tok() { awk -v n="$1" 'BEGIN{ if(n>=1000000) printf "%.1fM", n/1000000; else printf "%.0fK", n/1000 }'; }

ctx_text=""
if [ -n "$tokens" ]; then
  ctx_text="Ctx:$(fmt_tok "$tokens")/$(fmt_tok "$CTX_LIMIT")"
fi

# --- Model name (first 3 + last 3 chars: "Opus 5.6" -> "Opu5.6") ---
model_name="$(j '.model.display_name // empty')"
model_name="${model_name%% (*}"  # drop suffix like " (1M context)"
[ "${#model_name}" -gt 6 ] && model_name="${model_name:0:3}${model_name: -3}"

# --- Rate limit usage (Pro/Max only; absent otherwise) ---
rl_five_pct="$(j '.rate_limits.five_hour.used_percentage // empty')"
rl_five_reset="$(j '.rate_limits.five_hour.resets_at // empty')"
rl_week_pct="$(j '.rate_limits.seven_day.used_percentage // empty')"
rl_week_reset="$(j '.rate_limits.seven_day.resets_at // empty')"
now="$(date +%s)"

five_text=""
if [ -n "$rl_five_pct" ] && [ -n "$rl_five_reset" ]; then
  five_text="$(awk -v p="$rl_five_pct" -v reset="$rl_five_reset" -v now="$now" 'BEGIN{
    rem=reset-now; if(rem<0)rem=0
    h=int(rem/3600); m=int((rem%3600)/60)
    printf "%.0f%%(%dh%dm)", p, h, m
  }')"
fi

week_text=""
if [ -n "$rl_week_pct" ] && [ -n "$rl_week_reset" ]; then
  week_text="$(awk -v p="$rl_week_pct" -v reset="$rl_week_reset" -v now="$now" 'BEGIN{
    rem=reset-now; if(rem<0)rem=0
    d=int((rem+43200)/86400)
    printf "%.0f%%(%dd)", p, d
  }')"
fi

rl_text=""
if [ -n "$five_text" ] && [ -n "$week_text" ]; then
  rl_text="${five_text}/${week_text}"
else
  rl_text="${five_text}${week_text}"
fi

# --- Assemble ---
segments=()
[ -n "$caveman_badge" ] && segments+=("$caveman_badge")
[ -n "$model_name" ] && segments+=("${DIM}${model_name}${RESET}")
segments+=("${DIM}${dir_name}${RESET}")
[ -n "$ctx_text" ] && segments+=("${DIM}${ctx_text}${RESET}")
[ -n "$rl_text" ] && segments+=("${DIM}${rl_text}${RESET}")

sep="${DIM}|${RESET}"
out=""
for i in "${!segments[@]}"; do
  if [ "$i" -eq 0 ]; then out="${segments[$i]}"; else out="${out}${sep}${segments[$i]}"; fi
done
printf '%s' "$out"
