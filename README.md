# AI Dotfiles

Centralized AI coding assistant configs. Write once, sync everywhere.

Uses [rulesync](https://github.com/dyoshikawa/rulesync) to generate global configs for Claude Code and Codex from a single source of truth.

**Edit `.rulesync/`, never the generated `~/.claude/CLAUDE.md` or `~/.codex/AGENTS.md`.** The next `make sync` overwrites hand edits.

## Setup

On a new Mac, run [dotfiles](https://github.com/chris-nowicki/dotfiles) first. It
installs rulesync and Claude Code and records whether this is the work or personal
Mac. Then add your SSH key to GitHub and run:

```bash
git clone git@github.com:chris-nowicki/ai-dotfiles.git ~/AI-Tools && make -C ~/AI-Tools setup
```

`make setup` symlinks `~/.rulesync` to this repo and runs the first sync. On the work
Mac it also clones the private work vault to `~/Vaults/work` if it's missing. It's safe
to re-run. MCP servers still need a one-time sign-in: run `/mcp` in Claude Code.

## Two Layers

| Layer | Where | What goes in it |
|-------|-------|-----------------|
| Public base | `.rulesync/` in this repo | Anything useful on every Mac |
| Private work layer | `~/Vaults/work/.rulesync/` (private repo) | Work-only rules, skills, and MCP servers |

`make sync` combines them. Rule files are joined, skills are merged (the work layer wins
if names match), and a missing work layer is skipped.

- **Work Mac:** generates for Claude Code only. User-level MCP servers come from the work
  layer's `mcp.jsonc`, so one added with `claude mcp add --scope user` is removed by the
  next sync.
- **Personal Mac:** generates for Claude Code and Codex, and never touches MCP servers.

Use the `make` commands rather than running `rulesync generate` directly, which would
leave out the work layer and delete its skills.

## Usage

After editing any config files, sync your changes:

```bash
make sync
```

Other commands:

```bash
make dry-run          # Preview what will be generated
make check            # Verify generated files haven't drifted
make update-sources   # Bump skills pulled from upstream repos (rulesync.jsonc "sources")
make update-vendored  # Pull the latest version of vendored skills
```

## Vendored Skills

Some skills are authored elsewhere and copied in rather than written here. They're
listed in `vendored-skills.txt` (skill name plus the raw URL of its `SKILL.md`):

| Skill | Upstream |
|-------|----------|
| `humanizer` | [blader/humanizer](https://github.com/blader/humanizer) (MIT) |

Because the copies are committed, a fresh machine gets them from `make setup` alone
— no extra install step. To pick up upstream changes, run `make update-vendored`
then `make sync`. Don't hand-edit a vendored `SKILL.md`; the refresh overwrites it.

## What's Inside

All configs live in `.rulesync/`:

| Path | Purpose |
|------|---------|
| `rules/` | Coding guidelines — style, TypeScript, architecture |
| `commands/` | Slash commands (none yet) |
| `subagents/` | Specialized agents (planner) |
| `skills/` | Reusable skill sets |

## Adding Configs

Create a `.md` file in the appropriate directory. Each file needs frontmatter:

```markdown
---
root: true
targets: ["*"]
description: "What this config does"
globs: ["**/*"]
---

Your instructions here.
```

- `targets: ["*"]` sends to all AI tools
- `targets: ["claudecode"]` sends to specific tools only
- `globs` controls which files the rule applies to

Then run `make sync`.

## Repo Structure

```
ai-dotfiles/
├── .rulesync/           # Source of truth (edit these)
│   ├── rules/           # code-style.md (style, TS, architecture, git, AI config)
│   ├── subagents/       # planner
│   └── skills/          # one folder per skill
├── scripts/
│   └── update-vendored.sh  # Refreshes vendored skills from upstream
├── vendored-skills.txt   # Manifest of upstream-authored skills
├── rulesync.jsonc        # Rulesync config (targets, features, sources)
├── rulesync.lock         # Pinned commits for upstream skill sources
├── setup.sh              # Setup, safe to re-run (symlink, work vault, first sync)
├── Makefile              # sync, check, dry-run, setup, update-sources, update-vendored
└── README.md
```

## Learn More

- [rulesync documentation](https://github.com/dyoshikawa/rulesync)
- [Skills ecosystem](https://skills.sh/)
