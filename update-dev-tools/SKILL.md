---
name: update-dev-tools
description: Update this machine's core dev tooling — oh-my-zsh, Homebrew, mise (itself plus managed runtimes), and oh-my-pi/omp — with before/after version reporting. Use when the user asks to update or upgrade their dev tools, dotfiles tooling, or reports outdated tool versions.
---

# Update Dev Tools

Update the four core tools on this machine and report what changed.

Run all four unless the user names a subset. Capture the "before" state first, run updates in the order below, then report a before/after summary.

## Before

```bash
brew --version | head -1
brew outdated --verbose
mise --version
mise outdated || true
git -C ~/.oh-my-zsh log -1 --format='oh-my-zsh %h (%cr)'
omp --version
```

## 1. Homebrew (brew, and mise itself)

```bash
brew update
brew upgrade
brew cleanup
```

mise is installed via Homebrew on this machine — it is upgraded by `brew upgrade` above. Never run `mise self-update` here; it conflicts with Homebrew-managed installs.

## 2. mise managed runtimes

`~/.config/mise/config.toml` pins go, node, npm, python, ruby, and rust to `latest`, so upgrading means:

```bash
mise upgrade
mise ls --current
```

Already-running shells keep the old versions until re-activated. Tell the user a new shell (or `exec zsh`) picks them up.

## 3. oh-my-zsh

```bash
git -C ~/.oh-my-zsh pull --ff-only
```

Then update custom plugins (each is its own git repo):

```bash
for g in ~/.oh-my-zsh/custom/plugins/*/.git; do
  [ -d "$g" ] && git -C "${g%/.git}" pull --ff-only
done
```

`--ff-only` fails on local changes or divergence — do NOT `reset --hard` or force anything. Surface the failure and the repo's status to the user instead.

## 4. oh-my-pi (omp)

```bash
omp update
omp --version
```

Run this LAST: `omp update` replaces the binary at `~/.local/bin/omp` while this session is still running it. The current process keeps the old version and the new one applies on next launch. Do not restart or re-exec the session as part of this skill.

## Report

Finish with one table: tool | before | after | notes (e.g. "12 formulae upgraded", "python 3.15.0 → 3.15.1", "up to date").

- A failed step must not stop the remaining steps; list failures at the end with the exact error output.
- No destructive git operations anywhere. Local changes are the user's; report conflicts, never discard them.
