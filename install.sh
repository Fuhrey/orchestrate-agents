#!/bin/sh
# Symlink this repo into Claude Code's personal skills folder.
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.claude/skills/orchestrate-agents"
mkdir -p "$HOME/.claude/skills"
if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
  BACKUP="$DEST.bak.$(date +%Y%m%d%H%M%S)"
  mv "$DEST" "$BACKUP"
  echo "Existing skill moved to $BACKUP"
fi
ln -sfn "$SRC" "$DEST"
echo "Installed: $DEST -> $SRC"
