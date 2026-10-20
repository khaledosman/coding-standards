#!/bin/sh
# Links every skill in this repo into ~/.claude/skills so it loads in every project.
# Safe to run again. It never replaces a real folder, only its own links.
set -eu

repo_dir=$(cd "$(dirname "$0")" && pwd)
target_dir="$HOME/.claude/skills"
mkdir -p "$target_dir"

for skill_dir in "$repo_dir"/skills/*/; do
  name=$(basename "$skill_dir")
  link="$target_dir/$name"
  if [ -L "$link" ]; then
    rm "$link"
  elif [ -e "$link" ]; then
    echo "skip $name: $link exists and is not a link" >&2
    continue
  fi
  ln -s "${skill_dir%/}" "$link"
  echo "linked $name"
done

import_line="@$repo_dir/always.md"
claude_md="$HOME/.claude/CLAUDE.md"
if ! grep -qF "coding-standards/always.md" "$claude_md" 2>/dev/null; then
  echo "Add this line to $claude_md to load always.md in every session:"
  echo "  $import_line"
fi
