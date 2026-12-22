# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AI Dotfiles — a centralized configuration management system for AI coding assistants. It uses [rulesync](https://github.com/dyoshikawa/rulesync) to maintain a single source of truth in `.rulesync/` and generate global configs for Claude Code and Codex.

**Edit `.rulesync/`, never the generated `~/.claude/CLAUDE.md` or `~/.codex/AGENTS.md`** — the next `make sync` overwrites hand edits.

This is a configuration-only repository (no package.json, no build system, no tests).

## Key Commands

```bash
# Initial setup, safe to re-run — symlinks ~/.rulesync, clones the work vault (work Mac), syncs
make setup

# After editing any files in .rulesync/, regenerate global configs
make sync

# Preview what will be generated without writing files
make dry-run

# Bump declarative skill sources (rulesync.jsonc "sources") to latest upstream
make update-sources

# Re-download skills vendored from upstream repos (see vendored-skills.txt)
make update-vendored

# Verify generated files haven't drifted from source
make check
```

## Architecture

### How It Works

1. `.rulesync/` is the source of truth for all AI tool configurations
2. `setup.sh` symlinks `.rulesync/` to `~/.rulesync` for global access and runs initial sync
3. Running `make sync` generates `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, and skills in `~/.claude/skills/` and `~/.agents/skills/`
4. `rulesync.jsonc` controls which AI tools (`targets`) and config types (`features`) are generated

### Private Work Layer

This repo is public. Work-only rules, skills, and MCP servers live in
`~/Vaults/work/.rulesync/`, inside a private repo that exists only on the work Mac.
The `Makefile` passes both folders to rulesync with `--input-roots`. When the work
layer is present it also overrides `rulesync.jsonc` to generate for `claudecode` only
and to include `mcp`, which replaces Claude's whole user-level MCP list.

- Always use the `make` targets. A bare `rulesync generate -g` leaves out the work layer
  and deletes its skills.
- `--output-roots` is ignored in global mode, so it can't be used for a test run. Test
  with a throwaway home folder: `HOME=/tmp/test-home make -o install sync`.
- In skill frontmatter, Claude-only fields such as `argument-hint` go under a
  `claudecode:` key, or rulesync drops them.

### .rulesync/ Directory

| Path | Purpose |
|------|---------|
| `rules/` | Global instructions (`code-style.md` — style, TypeScript, architecture, git, and AI config). Frontmatter `root: true` means it applies globally. |
| `commands/` | Custom slash commands (none yet). Each `.md` file becomes a command. |
| `subagents/` | Specialized AI agent definitions (e.g., `planner.md` — read-only analysis agent). |
| `skills/` | Reusable instruction sets. Each skill is a directory containing a `SKILL.md`. Some are vendored from upstream repos — see below. |

### Declarative Skill Sources

`rulesync.jsonc` has a `sources` array of upstream repos that rulesync fetches itself.
`make sync` runs `rulesync install` first, which downloads the selected skills into
`.rulesync/skills/.curated/` (gitignored) at the commit pinned in `rulesync.lock`
(committed). `make update-sources` re-resolves every source to its latest commit and
rewrites the lockfile. A local skill in `.rulesync/skills/<name>/` with the same name
wins over a curated one. Add a new source with
`rulesync add owner/repo --skills <name>`.

Currently sourced: `herdr` (from [herdrdev/herdr](https://github.com/herdrdev/herdr)) and `bro`
(from [dmmulroy/skills](https://github.com/dmmulroy/skills), MIT).

### Vendored Skills

Skills listed in `vendored-skills.txt` (name + raw `SKILL.md` URL) are copied from
upstream repos, not authored here. `scripts/update-vendored.sh` re-downloads them and
overwrites the local copy, so never hand-edit a vendored `SKILL.md` — put local
changes in a separate skill or rule instead. The copies are committed, so `make setup`
on a new machine installs them without network access to the upstream repos.

Currently vendored: `humanizer` (from [blader/humanizer](https://github.com/blader/humanizer), MIT).

### Configuration Files

- **`rulesync.jsonc`** — Main config. `targets` is `claudecode` and `codexcli`; `features` controls what types of configs are generated; `delete: true` cleans up stale generated files. `preserveUnownedSkills` lists skills in `~/.claude/skills/` that rulesync must not delete because something else installed them (`synced` from claude.ai).
- **`Makefile`** — Shortcuts for `sync`, `check`, `dry-run`, `setup`, `update-sources`, and `update-vendored`.
- **Frontmatter in `.md` files** — Each config file has YAML frontmatter with a `targets` field. Use `["*"]` for all tools or specify specific targets like `["claudecode"]`.

### External Dependencies

- `rulesync` (npm package) — config generation engine
