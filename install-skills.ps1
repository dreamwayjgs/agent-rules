#Requires -Version 7
# Install the pinned agent skills from agent-skills.txt into ~/.agents/skills
# (read by OpenCode v2, omp and Crush; role files load them from there).
# Needs node (npx) and network. Provenance: ~/.agents/.skill-lock.json.
# Global rule files and template copies are no longer deployed: role files and the
# router live in each project, and setup/sync read templates from the dev-base clones.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot

if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
  throw 'npx (node) is required to install agent skills; nothing installed'
}

$skillsCli = 'skills@1.7.2'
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
