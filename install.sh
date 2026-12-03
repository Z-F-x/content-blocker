#!/bin/bash
# One-time setup (no sudo): ./install.sh   Re-run after changing block.sh or gui.applescript.
# macOS won't let the admin-run app read ~/Documents, so the working copy lives in ~/Library/Application Support.
set -euo pipefail
cd "$(dirname "$0")"
DEST="$HOME/Library/Application Support/ContentBlocker"
mkdir -p "$DEST" "$HOME/Applications"
cp block.sh "$DEST/"
[ -f "$DEST/blocklist.txt" ] || cp blocklist.txt "$DEST/"   # never overwrite your edits (made via the app)
osacompile -o "$HOME/Applications/Content Blocker.app" gui.applescript
echo "Installed. Open 'Content Blocker' from Spotlight or ~/Applications."
