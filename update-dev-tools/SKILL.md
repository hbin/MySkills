---
name: update-dev-tools
description: Update core dev tooling on any of the user's macOS machines — oh-my-zsh, Homebrew, mise, and the Tinycast cask (relaunched after upgrade) — detecting what is installed and how it was installed before updating, with before/after version reporting. Use when the user asks to update or upgrade their dev tools, dotfiles tooling, or reports outdated tool versions.
---

# Update Dev Tools

Update the core developer tools on this machine and report what changed.

Run all steps unless the user names a subset. Every tool below is **detected, not assumed**: if a tool is absent, record `skipped (not installed)` and continue — never install software as part of this skill.

## Before

Capture what exists and its current state:

```bash
command -v brew || ls /opt/homebrew/bin/brew /usr/local/bin/brew 2>/dev/null
command -v mise;  mise --version 2>/dev/null
[ -d ~/.oh-my-zsh ] && git -C ~/.oh-my-zsh log -1 --format='oh-my-zsh %h (%cr)'
```

State snapshots (ignore failures from absent tools):

```bash
brew outdated --verbose 2>/dev/null
mise outdated 2>/dev/null || true
```

PATH fallback: if `brew` is not on PATH but exists at `/opt/homebrew/bin/brew` (Apple Silicon) or `/usr/local/bin/brew` (Intel), put it on PATH first and use that `brew` for everything below:

```sh
export PATH="/opt/homebrew/bin:$PATH"   # /usr/local/bin on Intel
```

## 1. Homebrew

Absent → `skipped (not installed)`.

```bash
brew update
brew upgrade
brew cleanup
```

### Relaunch upgraded GUI apps (Tinycast)

Only on macOS, and only when the cask is installed — on other hosts or installs this is `skipped (not installed)`:

```bash
brew list --cask --versions tinycast 2>/dev/null
pgrep -f 'Tinycast.app/Contents/MacOS/Tinycast' || echo 'not running'
```

After `brew upgrade` has returned, make sure the *new* bundle is the one running:

1. If a process is running, quit it first so it does not stay on the pre-upgrade binary: `osascript -e 'quit app "Tinycast"'`, then wait for the process to disappear (a few seconds). Note in the report whether it was running before the upgrade.
2. Start it: `open -a Tinycast` (start it even if it was not running before — the user wants it running after every update).
3. Verify within ~10s: `pgrep -f 'Tinycast.app/Contents/MacOS/Tinycast'` and confirm the version with `brew list --cask --versions tinycast`.

A launch failure must not stop later steps: capture the exact error (`open` exit status / stderr, or no process after the wait), continue, and mark it prominently in the report as **Tinycast did not start** — do not bury it in the notes column.

## 2. mise

Absent → `skipped (not installed)`.

Install method decides the updater:

- `brew list --formula 2>/dev/null | grep -qx mise` → mise itself was already upgraded by step 1; skip `mise self-update` and go straight to the runtimes below.
- otherwise (official installer or other) → `mise self-update`.

Then upgrade the runtimes configured in `~/.config/mise/config.toml` (tools pinned to `latest` move to their newest versions):

```bash
mise upgrade
mise ls --current
```

Running shells keep the old versions until re-activated — tell the user a new shell (`exec zsh` or reopening the terminal) picks them up.

## 3. oh-my-zsh

`~/.oh-my-zsh` absent → `skipped (not installed)`.

```bash
git -C ~/.oh-my-zsh pull --ff-only
```

Update custom plugins and themes too — each is its own git repo (custom themes are usually clones, e.g. powerlevel10k), and a machine may have none:

```bash
for g in ~/.oh-my-zsh/custom/{plugins,themes}/*/.git; do
  [ -d "$g" ] && git -C "${g%/.git}" pull --ff-only
done
```

`--ff-only` fails on local changes or divergence — do NOT `reset --hard` or force anything. Surface the failure and the repo's status to the user instead.

## Report

Finish with one table: tool | before | after | notes (e.g. "12 formulae upgraded", "python 3.15.0 → 3.15.1", "already up to date", "skipped (not installed)").

- If Tinycast was installed, the table plus a one-line status must say whether it is running after the update; a failed launch gets its own highlighted line at the end (exact error), not just a notes cell.
- A failed step must not stop the remaining steps; list failures at the end with the exact error output.
- No destructive git operations anywhere. Local changes are the user's; report conflicts, never discard them.
