# AGENTS.md

Personal **agent skills** repo. Each top-level directory containing a `SKILL.md` is one skill; `install.sh` symlinks those directories into the skill folders of whatever agents are installed on the machine. There is no code to build, test, or lint — the "source" is prose plus bash snippets.

Clone path assumed by the README: `~/agent-skills` (remote `git@github.com:hbin/agent-skills.git`).

## Layout

```
install.sh                          symlink every skill into detected agents
README.md                           skill table + install/add-a-skill docs
<skill-name>/SKILL.md               one skill, frontmatter + instructions
```

## Dev loop

```bash
./install.sh                       # all detected agents
./install.sh omp claude            # force specific ones
./install.sh --dry-run workbuddy    # print what would change, touch nothing
```

- Agents: `omp`, `codex`, `claude`, `workbuddy`. `omp` and `codex` share `~/.agents/skills`, so that root is linked only once.
- Options may appear before or after agent names: `-n` / `--dry-run`, `-h` / `--help`. Unknown options exit 1.
- Detection = binary on `PATH` or config dir present (`~/.omp`, `~/.agents`, `~/.claude`, `~/.codex`, `~/.workbuddy`). Nothing installed → exits 1.
- `install.sh` is **idempotent**; re-run after renaming or deleting a skill so stale links get pruned.
- Symlinks mean `git pull` updates every agent at once — no re-link needed. New/renamed skills only appear in the *next* agent session.

## Conventions

**`SKILL.md` frontmatter** — exact `---` on both delimiter lines, no leading backslash, no trailing whitespace, keys `name` + `description` only:

```markdown
---
name: skill-name
description: What it does. Use when the user asks to <triggers>.
---
```

- `name` == directory name (lowercase, hyphenated).
- `description` is the routing surface — it must say *what* and *when*, in third person, naming the concrete tools/paths/hosts the user might mention.
- **Validate before committing.** Frontmatter is hand-written prose, so escaping bugs are the failure mode: a `\---` delimiter or trailing double spaces silently breaks the block and strict loaders reject the skill. Confirm the block parses and `name` matches the directory.

**Skill bodies** are instructions an agent follows, not programs:

- Run only what the user asked for; never widen scope because a step looks adjacent.
- **Detect, don't assume.** Absent tool → record `skipped (not installed)` and continue. Never install software as a side effect.
- **No destructive git anywhere.** `--ff-only` pulls only; on conflict or local changes, report the repo state — never `reset --hard`, never force.
- **Back up before overwriting a live file** (timestamped, alongside the original) and report the exact paths touched.
- **Credentials stay out of argv, shell history, logs, and chat.** Use existing SSH keys / config.
- **Ambiguity stops the write.** Multiple plausible targets → ask which one.
- Finish every skill with a compact report table (before → after, files changed, failures with exact error text).

**`install.sh` invariants**: stays POSIX-ish bash, `set -u`, no external deps; only prunes symlinks that point into this repo; skips (with a message) any target that is a real file/dir rather than a symlink; touches each root once.

**Docs**: every skill must have a row in the README table. Adding a skill = `mkdir`, write `SKILL.md`, `./install.sh`, README row, commit.

## Testing

No test suite. `./install.sh --dry-run` is the preview: it prints every link it would create or prune and changes nothing. For a real check, run it against a throwaway `HOME` (`HOME=$(mktemp -d) ./install.sh workbuddy`) instead of your own.
