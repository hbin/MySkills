# MySkills

My personal agent skills. `install.sh` symlinks each skill into the agents' skill folders.

## Skills

| Skill | Does |
| --- | --- |
| `update-dev-tools` | Update oh-my-zsh, brew, and mise, then relaunch the Tinycast cask and confirm it is running. Detects what's installed per machine, skips missing tools, prints a before/after table. |
| `media-library-curator` | General guidance for auditing, scraping and organizing movie/TV libraries, filling missing metadata from TMDB, with consistent Plex/Kodi/Jellyfin folder, file, NFO, artwork and subtitle naming. Library root and scraping tool are supplied at use time. |

## Install

```bash
git clone git@github.com:hbin/MySkills.git ~/MySkills
cd ~/MySkills
./install.sh              # detected agents only (binary or config dir present)
./install.sh --dry-run    # print what would change, touch nothing
```

Targets:

| Agent | Skill root |
| --- | --- |
| Codex | `~/.agents/skills` |
| Claude Code | `~/.claude/skills` |
| WorkBuddy | `~/.workbuddy/skills` |

Notes:

- Codex reads `~/.agents/skills` and follows symlinked skill folders.

After `git pull`, skills update everywhere — no re-linking. `install.sh` is idempotent; re-run it after renaming or deleting a skill so the stale link is pruned out of each agent's skill folder.

## Add a skill

1. `mkdir <skill-name>` and write `<skill-name>/SKILL.md` with `name` + `description` frontmatter
2. `./install.sh`
3. commit

New skills load in the next agent session.
