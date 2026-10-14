#!/usr/bin/env bash
# Symlink every skill in this repo into agent skill roots.
# Usage: ./install.sh [omp|claude|codex]...   (default: all three)
set -u

repo="$(cd "$(dirname "$0")" && pwd)"

root_for() {
  case "$1" in
    omp)    echo "$HOME/.agents/skills" ;;
    claude) echo "$HOME/.claude/skills" ;;
    codex)  echo "$HOME/.codex/skills" ;;
    *)      return 1 ;;
  esac
}

present() {  # installed = binary on PATH or config dir exists
  case "$1" in
    omp)    command -v omp    >/dev/null 2>&1 || [ -d "$HOME/.omp" ]    || [ -d "$HOME/.agents" ] ;;
    claude) command -v claude >/dev/null 2>&1 || [ -d "$HOME/.claude" ] ;;
    codex)  command -v codex  >/dev/null 2>&1 || [ -d "$HOME/.codex" ] ;;
  esac
}

if [ $# -gt 0 ]; then
  agents=("$@")
else
  agents=()
  for a in omp claude codex; do
    if present "$a"; then
      agents+=("$a")
    else
      echo "skip (agent not installed): $a"
    fi
  done
  if [ ${#agents[@]} -eq 0 ]; then
    echo "no agent detected; force with: ./install.sh <omp|claude|codex>..." >&2
    exit 1
  fi
fi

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
