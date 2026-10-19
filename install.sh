#!/usr/bin/env bash
# Symlink every skill in this repo into agent skill roots.
# Usage: ./install.sh [--dry-run] [omp|claude|codex|workbuddy]...   (default: all detected)
set -u

dry=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options] [agent]...

  -n, --dry-run   print what would change, touch nothing
  -h, --help      show this help

Agents: omp claude codex workbuddy (default: every agent detected)
EOF
}

requested=()
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) dry=1 ;;
    -h|--help)    usage; exit 0 ;;
    -*)           echo "unknown option: $arg" >&2; usage >&2; exit 1 ;;
    *)            requested[${#requested[@]}]="$arg" ;;
  esac
done

repo="$(cd -P "$(dirname "$0")" && pwd -P)"

root_for() {
  case "$1" in
    omp)       echo "$HOME/.agents/skills" ;;
    claude)    echo "$HOME/.claude/skills" ;;
    codex)     echo "$HOME/.agents/skills" ;;
    workbuddy) echo "$HOME/.workbuddy/skills" ;;
    *)      return 1 ;;
  esac
}

present() {  # installed = binary on PATH or config dir exists
  case "$1" in
    omp)       command -v omp       >/dev/null 2>&1 || [ -d "$HOME/.omp" ]    || [ -d "$HOME/.agents" ] ;;
    claude)    command -v claude    >/dev/null 2>&1 || [ -d "$HOME/.claude" ] ;;
    codex)     command -v codex     >/dev/null 2>&1 || [ -d "$HOME/.codex" ] ;;
    workbuddy) command -v workbuddy >/dev/null 2>&1 || [ -d "$HOME/.workbuddy" ] ;;
    *)         return 1 ;;
  esac
}

if [ ${#requested[@]} -gt 0 ]; then
  agents=("${requested[@]}")
  for agent in "${agents[@]}"; do
    root_for "$agent" >/dev/null || { echo "unknown agent: $agent (omp|claude|codex|workbuddy)" >&2; exit 1; }
  done
else
  agents=()
  for a in omp claude codex workbuddy; do
    if present "$a"; then
      agents[${#agents[@]}]="$a"
    else
      echo "skip (agent not installed): $a"
    fi
  done
  if [ ${#agents[@]} -eq 0 ]; then
    echo "no agent detected; force with: ./install.sh <omp|claude|codex|workbuddy>..." >&2
    exit 1
  fi
fi

linked_roots="|"  # omp and codex share a root; link each root once
for agent in "${agents[@]}"; do
  root="$(root_for "$agent")" || { echo "unknown agent: $agent (omp|claude|codex|workbuddy)" >&2; exit 1; }
  case "$linked_roots" in *"|$root|"*) continue ;; esac
  linked_roots="$linked_roots$root|"

  if [ ! -d "$root" ]; then
    if [ "$dry" = 1 ]; then
      echo "would create skill root: $root"
    else
      mkdir -p "$root"
    fi
  fi

  # Drop links left behind by a skill that was renamed or deleted in the repo.
  for link in "$root"/*; do
    [ -L "$link" ] || continue
    dest="$(readlink "$link")" || continue
    [ "$(dirname "$dest")" = "$repo" ] || continue  # only links this repo created
    [ -e "$link" ] && continue                      # still resolves
    if [ "$dry" = 1 ]; then
      echo "would unlink (skill removed): $link"
    else
      rm "$link"
      echo "unlinked (skill removed): $link"
    fi
  done

  for skill in "$repo"/*/; do
    name="$(basename "$skill")"
    [ -f "$skill/SKILL.md" ] || continue
    target="$root/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skip (not a symlink; remove it to link): $target"
      continue
    fi
    if [ "$dry" = 1 ]; then
      echo "would link: $target -> ${skill%/}"
    else
      ln -sfn "${skill%/}" "$target"
      echo "linked: $target -> ${skill%/}"
    fi
  done
done

if [ "$dry" = 1 ]; then
  echo "dry run: nothing changed"
fi
