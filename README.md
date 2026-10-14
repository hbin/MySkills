# agent-skills

Personal [Agent Skills](https://agentskills.io) — portable across my macOS machines and readable by any agent that scans a skills root (omp/oh-my-pi, Claude Code, Codex, …).

Each skill is a directory with a `SKILL.md` carrying `name` + `description` frontmatter. Agents discover the metadata, load the body on demand via `skill://<name>`, and can invoke it as `/skill:<name>`.

## Skills

| Skill | What it does |
| --- | --- |
| `update-dev-tools` | Update oh-my-zsh, Homebrew, mise, and oh-my-pi/omp. Detects what's installed and how it was installed per machine; skips-and-reports missing tools; before/after version table. |

## Install

Clone once per machine, then symlink each skill into every agent root you use. The repo is the single source of truth — symlinks mean `git pull` updates skills everywhere with no re-linking.

```bash
git clone <repo-url> ~/agent-skills

# omp / oh-my-pi (user-level)
mkdir -p ~/.agents/skills && ln -s ~/agent-skills/update-dev-tools ~/.agents/skills/update-dev-tools

# Claude Code
mkdir -p ~/.claude/skills && ln -s ~/agent-skills/update-dev-tools ~/.claude/skills/update-dev-tools

# Codex CLI
mkdir -p ~/.codex/skills && ln -s ~/agent-skills/update-dev-tools ~/.codex/skills/update-dev-tools
```

Project-scoped variant (repo-local skills): link into `<project>/.claude/skills/`, `<project>/.github/skills/`, or `<project>/.agent/skills/` instead.

Rules:

- link the **skill directory**, never `SKILL.md` or the repo root — discovery reads `<root>/<skill-name>/SKILL.md`
- the skill directory name must equal the frontmatter `name`
- prefer `$HOME` (or a relative link) over absolute paths so links survive different usernames/paths across machines
- discovery runs at session start — a newly linked skill loads in the **next** session

Verify: `read skill://update-dev-tools` in omp, or `ls ~/.claude/skills/update-dev-tools/SKILL.md`.

## Add a skill

1. `mkdir <skill-name>` — kebab-case, matches the planned `name`
2. write `<skill-name>/SKILL.md` with frontmatter:

   ```markdown
   ---
   name: <skill-name>
   description: When to use this skill, in one or two sentences. This is what the model matches on.
   ---

   # <Skill Title>

   Instructions…
   ```

3. keep any scripts/assets inside the skill directory; reference them via `skill://<skill-name>/…`
4. symlink into your agent roots, verify it loads, commit

## Conventions

- **detect, don't assume** — probe for tools/paths/versions instead of hardcoding this machine's setup
- **skip and report** — a missing tool is `skipped (not installed)`, never an invitation to install software
- **no destructive operations** — `--ff-only` pulls, no `reset --hard`; surface conflicts to the user
- **failures don't cascade** — one failed step reports with exact output and later steps still run
