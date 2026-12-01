#!/usr/bin/env bash
# Checks that the skill file is well-formed. Run from the repo root.
set -euo pipefail
f="skills/redesign-ui/SKILL.md"
[ -f "$f" ] || { echo "FAIL: missing $f"; exit 1; }
[ "$(head -n1 "$f")" = "---" ] || { echo "FAIL: frontmatter must start on line 1"; exit 1; }
name=$(sed -n 's/^name: *//p' "$f" | head -n1)
[ "$name" = "redesign-ui" ] || { echo "FAIL: name is '$name', expected 'redesign-ui' (must match folder)"; exit 1; }
desc=$(sed -n 's/^description: *//p' "$f" | head -n1)
if [ "${#desc}" -eq 0 ] || [ "${#desc}" -gt 1024 ]; then
  echo "FAIL: description must be 1-1024 chars (is ${#desc})"; exit 1
fi
lines=$(wc -l < "$f")
[ "$lines" -le 500 ] || echo "WARN: $lines lines (recommended <= 500)"
echo "OK: $name ($lines lines, description ${#desc} chars)"
