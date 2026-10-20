#!/bin/sh
# Links every skill in this repo into ~/.claude/skills so it loads in every project (Claude Code).
# Safe to run again. It only replaces or removes links that point into this repo.
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
skills_dir="$repo_dir/skills"
target_dir="$HOME/.claude/skills"
mkdir -p "$target_dir"

for skill_dir in "$skills_dir"/*/; do
  source_dir=${skill_dir%/}
  name=$(basename "$source_dir")
  link="$target_dir/$name"
  if [ -L "$link" ]; then
    if [ "$(readlink "$link")" = "$source_dir" ]; then
      continue
    fi
    case $(readlink "$link") in
      "$skills_dir"/*) ;;
      *)
        echo "skip $name: $link points somewhere else" >&2
        continue
        ;;
    esac
  elif [ -e "$link" ]; then
    echo "skip $name: $link exists and is not a link" >&2
    continue
  fi
  ln -sfn "$source_dir" "$link"
  echo "linked $name"
done

# Remove links to skills that were renamed or deleted in this repo
for link in "$target_dir"/*; do
  [ -L "$link" ] || continue
  link_target=$(readlink "$link")
  case $link_target in
    "$skills_dir"/*)
      if [ ! -d "$link_target" ]; then
        rm "$link"
        echo "removed $(basename "$link")"
      fi
      ;;
  esac
done

claude_md="$HOME/.claude/CLAUDE.md"
if ! grep -qF "coding-standards/always.md" "$claude_md" 2>/dev/null; then
  echo "Add this line to $claude_md to load always.md in every session:"
  echo "  @$repo_dir/always.md"
fi
