#!/usr/bin/env bash
# Install new skills / update existing ones in a repo's .claude/skills from .zip archives or unpacked folders.
#   bash apply-skills.sh <repo dir> <skill.zip | skill folder>...
# • The skill name comes from SKILL.md frontmatter (`name:`), not from the archive name.
# • An existing skill is replaced completely (files removed upstream disappear); a per-skill .gitignore
#   that only the repo has is kept.
# • Never shipped: __MACOSX, .DS_Store, node_modules/, *.bak*.
# • The root .gitignore gets an allowlist entry for a new skill; files are staged with `git add -f`
#   (some skills carry their own .gitignore that would hide them).
# Prints one line per skill: NEW <name> | UPDATED <name> | SAME <name>, and the list on the last line.
set -Eeuo pipefail
[[ $# -ge 2 ]] || { echo "Usage: bash apply-skills.sh <repo dir> <skill.zip|folder>..." >&2; exit 1; }
REPO="$(cd "$1" && pwd)"; shift
SK="$REPO/.claude/skills"; GI="$REPO/.gitignore"
[[ -d "$SK" ]] || { echo "✗ No $SK" >&2; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
names=()

clean() { # strip junk that must never ship
  find "$1" -name __MACOSX -prune -exec rm -rf {} + 2>/dev/null || true
  find "$1" \( -name .DS_Store -o -name '*.bak*' \) -exec rm -rf {} + 2>/dev/null || true
  find "$1" -name node_modules -prune -exec rm -rf {} + 2>/dev/null || true
}

i=0
for src in "$@"; do
  i=$((i + 1)); d="$TMP/in$i"; mkdir -p "$d"
  if [[ -d "$src" ]]; then cp -a "$src" "$d/"; else unzip -q -o "$src" -d "$d"; fi
  clean "$d"
  while IFS= read -r f; do
    sd="$(dirname "$f")"
    # Skip sub-skills nested inside another skill (e.g. wp-dev-kit/.claude/skills/*).
    p="$(dirname "$sd")"; nested=0
    while [[ "$p" != "$d" && "$p" == "$d"* ]]; do [[ -f "$p/SKILL.md" ]] && nested=1; p="$(dirname "$p")"; done
    ((nested)) && continue
    name="$(awk '/^---/{n++; next} n==1 && /^name:/{sub(/^name:[ \t]*/,""); gsub(/["\x27\r]/,""); print; exit}' "$f")"
    [[ -n "$name" ]] || name="$(basename "$sd")"
    [[ "$name" =~ ^[a-z0-9][a-z0-9._-]*$ ]] || { echo "✗ Bad skill name '$name' in $f" >&2; exit 1; }
    dst="$SK/$name"
    if [[ -d "$dst" ]]; then
      if diff -rq -x .gitignore "$dst" "$sd" >/dev/null 2>&1; then echo "SAME $name"; names+=("$name"); continue; fi
      keep=""; [[ -f "$dst/.gitignore" && ! -f "$sd/.gitignore" ]] && keep="$(cat "$dst/.gitignore")"
      rm -rf "$dst"; cp -a "$sd" "$dst"
      [[ -n "$keep" ]] && printf '%s\n' "$keep" > "$dst/.gitignore"
      echo "UPDATED $name"
    else
      cp -a "$sd" "$dst"; echo "NEW $name"
    fi
    names+=("$name")
    if [[ -f "$GI" ]] && grep -qx '\.claude/skills/\*' "$GI" && ! grep -qx "!\.claude/skills/$name/" "$GI"; then
      printf '\n# %s skill — ships with the project.\n!.claude/skills/%s/\n!.claude/skills/%s/**\n' "$name" "$name" "$name" >> "$GI"
    fi
    if git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      git -C "$REPO" add -A -f ".claude/skills/$name"; [[ -f "$GI" ]] && git -C "$REPO" add .gitignore
    fi
  done < <(find "$d" -name SKILL.md -not -path '*/node_modules/*' | sort)
done
((${#names[@]})) || { echo "✗ No SKILL.md found in the given archives" >&2; exit 1; }
echo "SKILLS: ${names[*]}"
