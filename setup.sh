#!/bin/bash
#
# Set up AI tools on this Mac. Safe to re-run any time.
#
# Run it after ~/Dotfiles/install.sh and after adding your SSH key to GitHub.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/.rulesync"
TARGET_DIR="$HOME/.rulesync"

# --- 1. Link ~/.rulesync to this repo ---
if [ -L "$TARGET_DIR" ]; then
  rm "$TARGET_DIR"
elif [ -e "$TARGET_DIR" ]; then
  echo "Error: $TARGET_DIR already exists and is not a symlink"
  echo "Please remove or backup it manually before running this script"
  exit 1
fi
ln -s "$SOURCE_DIR" "$TARGET_DIR"
echo "Linked $TARGET_DIR -> $SOURCE_DIR"

# --- 2. Generate the global configs ---
if command -v rulesync >/dev/null; then
  make -C "$SCRIPT_DIR" sync
  echo "Done! Global configs generated."
else
  echo "Next step: install rulesync (brew install rulesync), then run: make sync"
fi
