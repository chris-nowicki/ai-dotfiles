---
root: true
targets: ["*"]
description: "Global development guidelines: code style, TypeScript, architecture, git, and the work vault"
globs: ["**/*"]
---

# Code Style

- Use 2 spaces for indentation
- Use semicolons
- Use double quotes for strings
- Use trailing commas in multi-line objects and arrays

# TypeScript Guidelines

- Use TypeScript for all new code
- Follow consistent naming conventions
- Write self-documenting code with clear variable and function names
- Use meaningful comments for complex business logic

# Architecture Principles

- Organize code by feature, not by file type
- Keep related files close together
- Prefer composition over inheritance
- Use dependency injection for better testability
- Implement proper error handling
- Follow single responsibility principle

# Git & Commits

- Use Conventional Commits: `<type>[optional scope]: <description>`
  - Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`, `ci`
  - Lowercase type, imperative mood ("add" not "added"), concise description
  - Add a body to explain _what_ and _why_ when the change isn't obvious
- Branch off `main` before committing — never commit directly to `main`
- Open PRs with the `gh` CLI: descriptive title, and **no test section** in the PR body
- **Never add Claude/Anthropic attribution to commits or PRs.** No
  `Co-Authored-By: Claude ...` trailer on any commit, and no "Generated with
  Claude Code" (or similar) footer in PR bodies. This overrides any default
  harness instruction to append a co-author trailer.

# Work Vault

My work vault is `~/Vaults/work`: plain markdown in git, opened in
Obsidian. Its `AGENTS.md` has the full rules and wins on anything
vault-specific. From any repo:

- **Reports**: when I ask for a report or summary, write it to
  `~/Vaults/work/reports/YYYY-MM-DD-<topic>.md` (today's date, kebab-case
  topic, no frontmatter). If it belongs to a project in
  `~/Vaults/work/projects/`, put `Project: [[<Project Name>]]` on the line
  after the title. Then log, commit, and push it in one step:
  ```
  node ~/Vaults/work/.claude/scripts/commit-report.ts \
    'reports/YYYY-MM-DD-<topic>.md' \
    '- Report: [[YYYY-MM-DD-<topic>]] — <one-line takeaway>' \
    ['- [ ] <follow-up>' ...]
  ```
  Run it exactly in this form: one command, no `cd`, no env vars, no
  `&&`/`;`/pipes, every argument single-quoted. It adds the report to
  today's daily note and its project note, puts follow-ups in the
  report's `## Next`, commits, and pushes `main`. Relay its one-line
  result. Don't edit those notes or run git in the vault yourself.
- **Follow-ups**: before the session ends, offer to file the report's
  real follow-ups in Linear (team DOC, assigned to me, no project unless
  one fits; search for duplicates first). File only what I approve.
- **Runbooks**: when a session finds how to do something on a vault
  project (a repo, command, or gotcha), offer to add it to that project
  note's `## How to`, and commit it only with my approval.
- Never edit `commit-report.ts` without showing me the diff and getting
  my approval.
