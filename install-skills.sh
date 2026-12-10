#!/usr/bin/env bash
# Install the pinned agent skills from agent-skills.txt into ~/.agents/skills
# (read by OpenCode v2, omp and Crush; role files load them from there).
# Needs node (npx) and network. Provenance: ~/.agents/.skill-lock.json.
# Global rule files and template copies are no longer deployed: role files and the
# router live in each project, and setup/sync read templates from the dev-base clones.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ $# -eq 0 ]] || { echo "usage: $0" >&2; exit 1; }

if ! command -v npx >/dev/null; then
  echo "npx (node) is required to install agent skills; nothing installed" >&2
  exit 1
fi

OUT="$(mktemp)"
trap 'rm -f "$OUT"' EXIT

SKILLS_CLI="skills@1.7.2"
while read -r repo ref names; do
  [[ -z "$repo" || "$repo" == \#* ]] && continue
  args=()
  for n in $names; do args+=(-s "$n"); done
  if ! npx -y "$SKILLS_CLI" add "https://github.com/$repo/tree/$ref" -g -a pi "${args[@]}" -y >"$OUT" 2>&1 </dev/null; then
    cat "$OUT" >&2; echo "skills add failed for $repo@$ref" >&2; exit 1
  fi
  echo "installed $repo@$ref: $names"
done < "$REPO/agent-skills.txt"

# Local skills (this repo's skills/<name>/) -> ~/.agents/skills/<name>, replacing any
# earlier copy. Adapted texts kept in this repo; provenance in skills/NOTICE.md.
if [[ -d "$REPO/skills" ]]; then
  mkdir -p "$HOME/.agents/skills"
  for d in "$REPO"/skills/*/; do
    n="$(basename "$d")"
    rm -rf "$HOME/.agents/skills/$n"
    cp -R "$d" "$HOME/.agents/skills/$n"
    echo "copied local skill $n"
  done
fi
