#!/usr/bin/env bash
# Only link skills defined in this checkout. Agents and tools can install
# their own skills in either directory.
set -euo pipefail
shopt -s nullglob
source_skills="$CHEZMOI_SOURCE_DIR/dot_agents/exact_skills"
mkdir -p "$HOME/.claude/skills"
cd "$HOME/.claude/skills"
for link in *; do
  if [[ -L "$link" && "$(readlink "$link")" == "../../.agents/skills/$link" && ! -f "$source_skills/exact_$link/SKILL.md" ]]; then
    unlink "$link"
  fi
done
for skill in "$source_skills"/exact_*/SKILL.md; do
  folder="${skill%/SKILL.md}"
  name="${folder##*/exact_}"
  [[ -e "$name" || -L "$name" ]] || ln -s "../../.agents/skills/$name" "$name"
done
