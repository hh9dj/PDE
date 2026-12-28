#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$SCRIPT_DIR/settings.json" ]; then
    SCRIPT_DIR="${GEMINI_CONFIG_DIR:-$HOME/PDE/wsl/gemini}"
fi
TARGET_DIR="${1:-$HOME/.gemini}"

mkdir -p "$TARGET_DIR"

# Merge settings.json with priority to current repository settings
SOURCE_SETTINGS="$SCRIPT_DIR/settings.json"
TARGET_SETTINGS="$TARGET_DIR/settings.json"

if [ -s "$TARGET_SETTINGS" ] && jq -e . "$TARGET_SETTINGS" >/dev/null 2>&1; then
    jq -s '.[0] * .[1]' "$TARGET_SETTINGS" "$SOURCE_SETTINGS" > "${TARGET_SETTINGS}.tmp"
    mv "${TARGET_SETTINGS}.tmp" "$TARGET_SETTINGS"
else
    jq '.' "$SOURCE_SETTINGS" > "${TARGET_SETTINGS}.tmp"
    mv "${TARGET_SETTINGS}.tmp" "$TARGET_SETTINGS"
fi

# Overwrite keybindings.json using jq
SOURCE_KEYBINDINGS="$SCRIPT_DIR/keybindings.json"
TARGET_KEYBINDINGS="$TARGET_DIR/keybindings.json"

if [ -f "$SOURCE_KEYBINDINGS" ]; then
    jq '.' "$SOURCE_KEYBINDINGS" > "${TARGET_KEYBINDINGS}.tmp"
    mv "${TARGET_KEYBINDINGS}.tmp" "$TARGET_KEYBINDINGS"
fi

# Copy policies directory
SOURCE_POLICIES="$SCRIPT_DIR/policies"
TARGET_POLICIES="$TARGET_DIR/policies"

if [ -d "$SOURCE_POLICIES" ]; then
    mkdir -p "$TARGET_POLICIES"
    cp -r "$SOURCE_POLICIES/." "$TARGET_POLICIES/"
fi

# Copy GEMINI.md instructions
SOURCE_GEMINI_MD="$SCRIPT_DIR/GEMINI.md"
TARGET_GEMINI_MD="$TARGET_DIR/GEMINI.md"

if [ -f "$SOURCE_GEMINI_MD" ]; then
    cp "$SOURCE_GEMINI_MD" "$TARGET_GEMINI_MD"
fi

# Copy skills directory
SOURCE_SKILLS="$SCRIPT_DIR/skills"
TARGET_SKILLS="$TARGET_DIR/skills"

if [ -d "$SOURCE_SKILLS" ]; then
    mkdir -p "$TARGET_SKILLS"
    cp -r "$SOURCE_SKILLS/." "$TARGET_SKILLS/"
fi

echo "Gemini configuration applied to $TARGET_DIR from $SCRIPT_DIR"

