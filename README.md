# agent-skills

My personal agent skills, shared by omp, Claude Code, Codex, and WorkBuddy. Git is the source of truth; `install.sh` symlinks each skill into the agents' skill folders.

## Skills

| Skill | Does |
| --- | --- |
| `update-dev-tools` | Update oh-my-zsh, brew, mise, and oh-my-pi/omp. Detects what's installed per machine, skips missing tools, prints a before/after table. |

## Install

```bash
git clone <repo-url> ~/agent-skills
cd ~/agent-skills
./install.sh              # detected agents only (binary or config dir present)
./install.sh workbuddy    # force an agent it couldn't detect
```

Targets:

| Agent | Skill root |
| --- | --- |
| omp, Codex | `~/.agents/skills` |
| Claude Code | `~/.claude/skills` |
| WorkBuddy | `~/.workbuddy/skills` |

Notes:

- Codex reads `~/.agents/skills` and follows symlinked skill folders; that's why it shares omp's root.

After `git pull`, skills update everywhere — no re-linking.

## Add a skill

1. `mkdir <skill-name>` and write `<skill-name>/SKILL.md` with `name` + `description` frontmatter
2. `./install.sh`
3. commit

New skills load in the next agent session.
