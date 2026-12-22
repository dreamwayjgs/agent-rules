[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Esc = [char]27
$Reset = "${Esc}[0m"
$Dim = "${Esc}[2m"

# --- Read stdin JSON (session/context/cwd info) ---
$rawInput = (New-Object System.IO.StreamReader([Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)).ReadToEnd()
$data = $null
if ($rawInput) {
    try { $data = $rawInput | ConvertFrom-Json } catch {}
}

# --- Caveman badge (hooks/ copy made by dev-base UPDATE.md step 2) ---
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
$CavemanScript = Join-Path $ClaudeDir "hooks\caveman-statusline.ps1"
$cavemanBadge = ""
if (Test-Path $CavemanScript) {
    try {
        $cavemanBadge = (& pwsh -NoProfile -ExecutionPolicy Bypass -File $CavemanScript) -join ""
    } catch {}
}

# --- Current working directory ---
$cwd = $null
if ($data) {
    if ($data.workspace -and $data.workspace.current_dir) { $cwd = $data.workspace.current_dir }
    elseif ($data.cwd) { $cwd = $data.cwd }
}
if (-not $cwd) { $cwd = (Get-Location).Path }
$dirName = Split-Path -Leaf $cwd
if ([string]::IsNullOrEmpty($dirName)) { $dirName = $cwd }

# --- Context: used tokens / auto-compact window ---
# Limit: settings.json modelSettings[model.id].autoCompactWindow (written by /config);
# absent -> 400000, Claude Code's built-in default (not exposed in stdin; verified 2026-12-07).
$ctxText = ""
$tokens = $null
if ($data -and $data.context_window -and $null -ne $data.context_window.total_input_tokens) {
    $tokens = [double]$data.context_window.total_input_tokens
}
if ($null -eq $tokens) {
    # Fallback: compute from transcript_path jsonl (last usage-bearing message).
    $tp = if ($data) { $data.transcript_path } else { $null }
    if ($tp -and (Test-Path -LiteralPath $tp)) {
        try {
            $lines = Get-Content -LiteralPath $tp -Tail 400
            for ($i = $lines.Count - 1; $i -ge 0; $i--) {
                try { $o = $lines[$i] | ConvertFrom-Json } catch { continue }
                $u = $o.message.usage
                if ($u -and $null -ne $u.input_tokens) {
                    $tokens = [double]$u.input_tokens + [double]$u.cache_read_input_tokens + [double]$u.cache_creation_input_tokens
                    break
                }
            }
        } catch {}
    }
}
if ($null -ne $tokens) {
    $limit = $null
    try {
        $mid = $data.model.id
        if ($mid) {
            $settings = Get-Content -Raw -LiteralPath (Join-Path $ClaudeDir "settings.json") | ConvertFrom-Json
            $limit = $settings.modelSettings.$mid.autoCompactWindow
        }
    } catch {}
    if (-not $limit) { $limit = 400000 }
    $fmt = { param($n) if ($n -ge 1000000) { "{0:0.0}M" -f ($n / 1000000) } else { "{0:0}K" -f ($n / 1000) } }
    $ctxText = "Ctx:$(& $fmt $tokens)/$(& $fmt ([double]$limit))"
}

# --- Model name (first 3 + last 3 chars: "Opus 5.6" -> "Opu5.6") ---
$modelName = if ($data -and $data.model -and $data.model.display_name) { $data.model.display_name } else { $null }
if ($modelName) {
    $modelName = $modelName -replace ' \(.*$', ''  # drop suffix like " (1M context)"
    if ($modelName.Length -gt 6) { $modelName = $modelName.Substring(0, 3) + $modelName.Substring($modelName.Length - 3) }
}

# --- Rate limit usage (Pro/Max only; absent otherwise) ---
$rlText = ""
if ($data -and $data.rate_limits) {
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $fiveText = ""
    $fh = $data.rate_limits.five_hour
    if ($fh -and $null -ne $fh.used_percentage -and $null -ne $fh.resets_at) {
        $rem = [double]$fh.resets_at - $now
        if ($rem -lt 0) { $rem = 0 }
        $h = [math]::Floor($rem / 3600)
        $m = [math]::Floor(($rem % 3600) / 60)
        $fiveText = "{0:N0}%({1}h{2}m)" -f [double]$fh.used_percentage, $h, $m
    }
    $weekText = ""
    $sd = $data.rate_limits.seven_day
    if ($sd -and $null -ne $sd.used_percentage -and $null -ne $sd.resets_at) {
        $rem = [double]$sd.resets_at - $now
        if ($rem -lt 0) { $rem = 0 }
        $d = [math]::Floor(($rem + 43200) / 86400)
        $weekText = "{0:N0}%({1}d)" -f [double]$sd.used_percentage, $d
    }
    if ($fiveText -and $weekText) { $rlText = "$fiveText/$weekText" }
    else { $rlText = "$fiveText$weekText" }
}

# --- Assemble ---
$segments = @()
if ($cavemanBadge) { $segments += $cavemanBadge }
if ($modelName) { $segments += "${Dim}${modelName}${Reset}" }
$segments += "${Dim}${dirName}${Reset}"
if ($ctxText) { $segments += "${Dim}${ctxText}${Reset}" }
if ($rlText) { $segments += "${Dim}${rlText}${Reset}" }

[Console]::Write(($segments -join "${Dim}|${Reset}"))
