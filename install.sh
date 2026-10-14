#!/usr/bin/env bash
# Symlink every skill in this repo into agent skill roots.
# Usage: ./install.sh [omp|claude|codex]...   (default: all three)
set -u

repo="$(cd "$(dirname "$0")" && pwd)"

if [ $# -gt 0 ]; then
  agents=("$@")
else
  agents=(omp claude codex)
fi

root_for() {
  case "$1" in
    omp)    echo "$HOME/.agents/skills" ;;
    claude) echo "$HOME/.claude/skills" ;;
    codex)  echo "$HOME/.codex/skills" ;;
    *)      return 1 ;;
  esac
}

for agent in "${agents[@]}"; do
  root="$(root_for "$agent")" || { echo "unknown agent: $agent (omp|claude|codex)" >&2; exit 1; }
  mkdir -p "$root"
  for skill in "$repo"/*/; do
    name="$(basename "$skill")"
    [ -f "$skill/SKILL.md" ] || continue
    target="$root/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skip (not a symlink): $target"
      continue
    fi
    ln -sfn "${skill%/}" "$target"
    echo "linked: $target -> ${skill%/}"
  done
done
