# agent-skills

Personal [Agent Skills](https://agentskills.io) — one git repo, symlinked into each agent. Readable by omp, Claude Code, Codex, or any agent that scans a skills root.

Each skill is a directory with a `SKILL.md` carrying `name` + `description` frontmatter; agents load it on demand as `skill://<name>` or `/skill:<name>`.

## Skills

| Skill | Does |
| --- | --- |
| `update-dev-tools` | Update oh-my-zsh, brew, mise, and oh-my-pi/omp. Detects what's installed per machine, skips-and-reports missing tools, prints a before/after table. |

## Install

```bash
git clone <repo-url> ~/agent-skills

mkdir -p ~/.agents/skills && ln -s ~/agent-skills/update-dev-tools ~/.agents/skills/update-dev-tools   # omp
mkdir -p ~/.claude/skills && ln -s ~/agent-skills/update-dev-tools ~/.claude/skills/update-dev-tools   # Claude Code
mkdir -p ~/.codex/skills  && ln -s ~/agent-skills/update-dev-tools ~/.codex/skills/update-dev-tools    # Codex
```

Keep only the lines for agents you use. Link the skill **directory** (its name must match the frontmatter `name`). `git pull` then updates every machine — no re-linking. New skills load next session; verify with `read skill://update-dev-tools`.

## Add a skill

1. `mkdir <skill-name>` (kebab-case)
2. write `<skill-name>/SKILL.md`:

```markdown
---
name: <skill-name>
description: When to use it — this is what the model matches on.
---

# <Skill Title>

Instructions…
```

3. symlink into your agent roots, verify it loads, commit.

## Conventions

- **detect, don't assume** — probe for tools/paths; a missing tool is `skipped (not installed)`, never an install prompt
- **no destructive git** — `--ff-only` pulls; surface conflicts, never discard
- **failures don't cascade** — report exact output, keep going
