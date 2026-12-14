#!/usr/bin/env bash
# Installs or updates the do-task skill for Claude Code (terminal and desktop app).
# Usage: curl -fsSL https://raw.githubusercontent.com/cbevss/claude-do-task/main/install.sh | bash

# Everything runs from main, so a partly downloaded script does nothing.
main() {
  set -euo pipefail

  local url="https://raw.githubusercontent.com/cbevss/claude-do-task/main/.claude/skills/do-task/SKILL.md"
  local dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/do-task"
  local file="$dest/SKILL.md"

  temp="$(mktemp)"
  trap 'rm -f "$temp"' EXIT

  curl -fsSL "$url" -o "$temp"
  if [ "$(head -n 2 "$temp")" != "$(printf -- '---\nname: do-task')" ]; then
    echo "The download isn't the do-task skill. Nothing was installed." >&2
    exit 1
  fi

  if [ -f "$file" ]; then
    if cmp -s "$temp" "$file"; then
      echo "do-task is already up to date: $file"
      exit 0
    fi
    local backup
    backup="$file.$(date +%Y%m%d%H%M%S).bak"
    cp "$file" "$backup"
    echo "Backed up the previous version: $backup"
  fi

  mkdir -p "$dest"
  cat "$temp" > "$file"
  echo "Installed do-task: $file"
  echo "Type /do-task in Claude Code. If it isn't listed, run /reload-skills or start a new session."
}

main
