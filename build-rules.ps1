#Requires -Version 7
[CmdletBinding()]
param(
  # Omitted: every harness whose CLI is on PATH (skipped ones are printed).
  [ValidateNotNullOrEmpty()]
  [ValidateSet('claude', 'crush', 'omp', 'opencode')]
  [string[]]$Targets,
  # The one Claude config folder under -TargetHome written per run; run again for
  # another account folder.
  [ValidatePattern('^[^/\\]+$')]
  [ValidateScript({ $_ -notin '.', '..' })]
  [string]$ClaudeDir = '.claude',
  # Rule files, templates and this repo's local skills go under -TargetHome. Manifest
  # skills are installed by the `skills` CLI, which only targets the real $HOME; when
  # -TargetHome differs that step is skipped and reported, so an isolated run never
  # touches $HOME.
  [string]$TargetHome = $HOME
)

$ErrorActionPreference = 'Stop'
if (-not $PSBoundParameters.ContainsKey('Targets')) {
  $Targets = @(foreach ($t in 'claude', 'crush', 'omp', 'opencode') {
      if ((Get-Command $t -ErrorAction SilentlyContinue) -or ($t -eq 'claude' -and $PSBoundParameters.ContainsKey('ClaudeDir'))) { $t }
      else { Write-Host "skip $t (not on PATH)" }
    })
}
if ($PSBoundParameters.ContainsKey('ClaudeDir') -and $Targets -notcontains 'claude') {
  throw '-ClaudeDir requires the claude target'
}

$repo = $PSScriptRoot

# Skills are installed with the `skills` CLI via npx; without it the build would
# leave ~/.agents/skills stale, so fail before writing anything (including the
# first-run config file).
if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
  throw 'npx (node) is required to install agent skills; nothing written'
}

# The three-man-team fork is cloned next to this repo by dev-base (repos.txt +
# bootstrap.sh); its templates are deployed to a harness-neutral path below.
$devBase = Split-Path -Parent $repo
$tmt = Join-Path $devBase 'three-man-team'
if (-not (Test-Path -LiteralPath (Join-Path $devBase 'repos.txt')) -or -not (Test-Path -LiteralPath (Join-Path $tmt 'templates'))) {
  throw 'this repo must sit in dev-base next to three-man-team (run dev-base/bootstrap.sh); nothing written'
}

$fragments = @(
  (Join-Path $repo 'fragments/00-core.md')
  (Join-Path $repo 'fragments/10-three-man-team.md')
)

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$content = ($fragments | ForEach-Object { [System.IO.File]::ReadAllText($_, $utf8NoBom).TrimEnd("`r", "`n") }) -join "`n`n"
$content += "`n"
# omp and Crush have no session-start hook: append activation block (default off).
$activation = $content + "`n" + [System.IO.File]::ReadAllText((Join-Path $repo 'fragments/90-activation.md'), $utf8NoBom)

function Write-Out([string]$Destination, [string]$Text) {
  [System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($Destination)) | Out-Null
  [System.IO.File]::WriteAllText($Destination, $Text, $utf8NoBom)
  "wrote $Destination"
}

if ($Targets -contains 'claude') {
  Write-Out (Join-Path $TargetHome "$ClaudeDir/CLAUDE.md") $content
}
if ($Targets -contains 'opencode') {
  Write-Out (Join-Path $TargetHome '.config/opencode/AGENTS.md') $content
}
if ($Targets -contains 'omp') {
  Write-Out (Join-Path $TargetHome '.omp/agent/AGENTS.md') $activation
}
if ($Targets -contains 'crush') {
  # Crush on Windows may read another config path; this one is unverified there.
  if ($IsWindows) { Write-Warning 'Crush on Windows is unverified (claude-settings-example#1)' }
  Write-Out (Join-Path $TargetHome '.config/crush/CRUSH.md') $activation
}

# Templates -> ~/.config/agent-rules (harness-neutral, like ~/.config/machine-context).
# three-man-team is a plain copy of the fork's templates/ (no .git); SOURCE records
# the clone path and commit so sync prompts can diff against the git clone.
$rules = Join-Path $TargetHome '.config/agent-rules'
foreach ($template in @('project-rules.md', '.claudeignore')) {
  $text = [System.IO.File]::ReadAllText((Join-Path $repo "templates/$template"), $utf8NoBom)
  Write-Out (Join-Path $rules $template) $text
}
$tmtOut = Join-Path $rules 'three-man-team'
if (Test-Path -LiteralPath $tmtOut) { Remove-Item -LiteralPath $tmtOut -Recurse -Force }
New-Item -ItemType Directory -Path $tmtOut -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $tmt 'templates') -Destination (Join-Path $tmtOut 'templates') -Recurse
$commit = (& git -C $tmt rev-parse --short HEAD).Trim()
Write-Out (Join-Path $tmtOut 'SOURCE') "clone=$tmt`ncommit=$commit`n"

# Agent skills -> ~/.agents/skills (read by OpenCode v2, omp, and Crush; Claude Code
# uses its own plugins). Source = agent-skills.txt, fetched at the pinned ref with the
# `skills` CLI (needs node + network). Provenance: ~/.agents/.skill-lock.json.
$skillsCli = 'skills@1.7.2'
$isolated = [System.IO.Path]::GetFullPath($TargetHome).TrimEnd('\', '/') -ne [System.IO.Path]::GetFullPath($HOME).TrimEnd('\', '/')
if ($isolated) {
  "skip skills: -TargetHome '$TargetHome' differs from HOME; the skills CLI only installs to the real HOME"
} else {
  foreach ($line in Get-Content -LiteralPath (Join-Path $repo 'agent-skills.txt') -Encoding utf8) {
    $line = $line.Trim()
    if (-not $line -or $line.StartsWith('#')) { continue }
    $parts = $line -split '\s+'
    $source = $parts[0]; $ref = $parts[1]; $names = $parts[2..($parts.Length - 1)]
    $skillArgs = @($names | ForEach-Object { '-s'; $_ })
    $log = & npx -y $skillsCli add "https://github.com/$source/tree/$ref" -g -a pi @skillArgs -y 2>&1
    if ($LASTEXITCODE -ne 0) { $log | Write-Host; throw "skills add failed for $source@$ref" }
    "installed $source@${ref}: $($names -join ' ')"
  }
}

# Local skills (this repo's skills/<name>/) -> ~/.agents/skills/<name>, replacing any
# earlier copy. Adapted texts kept in this repo; provenance in skills/NOTICE.md.
# A plain copy, so it also runs under -TargetHome (the skills CLI step above does not).
$localSkills = Join-Path $repo 'skills'
if (Test-Path -LiteralPath $localSkills) {
  $skillsOut = Join-Path $TargetHome '.agents/skills'
  New-Item -ItemType Directory -Path $skillsOut -Force | Out-Null
  foreach ($d in Get-ChildItem -LiteralPath $localSkills -Directory) {
    $dest = Join-Path $skillsOut $d.Name
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath $d.FullName -Destination $dest -Recurse
    "copied local skill $($d.Name)"
  }
}
