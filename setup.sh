#!/bin/bash
#
# Set up AI tools on this Mac. Safe to re-run any time.
#
# Run it after ~/Dotfiles/install.sh and after adding your SSH key to GitHub.
# On the work Mac it also clones the private work vault, which holds the
# work-only rules, skills, and MCP servers.

set -euo pipefail

VAULT_REPO="git@github.com:chris-nowicki/work-vault.git"
VAULT_DIR="$HOME/Vaults/work"
MACHINE_FILE="$HOME/.config/dotfiles/machine" # "work" or "personal", set by dotfiles
CLAUDE_SETTINGS="$HOME/.claude/settings.json"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/.rulesync"
TARGET_DIR="$HOME/.rulesync"

# --- 1. Which machine is this? ---
if [ -f "$MACHINE_FILE" ]; then
  MACHINE="$(<"$MACHINE_FILE")"
else
  MACHINE="personal"
  echo "No $MACHINE_FILE found, so treating this as a personal Mac."
fi
echo "Setting up AI tools for the $MACHINE Mac"

# --- 2. Link ~/.rulesync to this repo ---
if [ -L "$TARGET_DIR" ]; then
  rm "$TARGET_DIR"
elif [ -e "$TARGET_DIR" ]; then
  echo "Error: $TARGET_DIR already exists and is not a symlink"
  echo "Please remove or backup it manually before running this script"
  exit 1
fi
ln -s "$SOURCE_DIR" "$TARGET_DIR"
echo "Linked $TARGET_DIR -> $SOURCE_DIR"

# --- 3. Work Mac only: vault and permissions ---
# Add a Claude Code permission if it's missing, keeping everything else.
allow_permission() {
  local rule="$1" tmp
  if jq -e --arg rule "$rule" '(.permissions.allow // []) | index($rule)' \
    "$CLAUDE_SETTINGS" >/dev/null; then
    return
  fi
  tmp="$(mktemp)"
  jq --arg rule "$rule" '.permissions.allow = ((.permissions.allow // []) + [$rule])' \
    "$CLAUDE_SETTINGS" >"$tmp"
  cat "$tmp" >"$CLAUDE_SETTINGS" # keeps the file's permissions
  rm "$tmp"
  echo "Allowed in Claude Code: $rule"
}

if [ "$MACHINE" = "work" ]; then
  if [ -e "$VAULT_DIR" ]; then
    echo "Work vault already at $VAULT_DIR (left as is)"
  else
    mkdir -p "$(dirname "$VAULT_DIR")"
    if ! git clone "$VAULT_REPO" "$VAULT_DIR"; then
      echo "Error: couldn't clone the work vault. Add your SSH key to GitHub, then re-run."
      exit 1
    fi
  fi

  mkdir -p "$(dirname "$CLAUDE_SETTINGS")"
  [ -s "$CLAUDE_SETTINGS" ] || echo '{}' >"$CLAUDE_SETTINGS"
  if jq empty "$CLAUDE_SETTINGS" 2>/dev/null; then
    # Lets agents commit vault reports without a prompt.
    # shellcheck disable=SC2088 # the literal ~ is part of the rule
    allow_permission "Bash(node ~/Vaults/work/.claude/scripts/commit-report.ts *)"
    allow_permission "Bash(node $VAULT_DIR/.claude/scripts/commit-report.ts *)"
  else
    echo "Warning: $CLAUDE_SETTINGS isn't valid JSON, so permissions weren't added"
  fi
fi

# --- 4. Generate the global configs ---
if command -v rulesync >/dev/null; then
  make -C "$SCRIPT_DIR" sync
  echo "Done! Global configs generated."
else
  echo "Next step: install rulesync (brew install rulesync), then run: make sync"
fi
