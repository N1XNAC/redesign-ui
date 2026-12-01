#!/usr/bin/env bash
# Installs the redesign-ui skill for one or more AI coding agents.
set -euo pipefail

SKILL="redesign-ui"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$HERE/skills/$SKILL"

AGENT="all"
SCOPE="project"
DEST_ROOT="$PWD"
UNINSTALL=0

usage() {
  cat <<USAGE
Usage: ./install.sh [--agent claude|opencode|codex|antigravity|all] [--global] [--project-dir DIR] [--uninstall]

  --agent        which agent to install for (default: all)
  --global       install in your home directory instead of a project
  --project-dir  project to install into (default: current directory)
  --uninstall    remove the skill instead of installing it
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) AGENT="${2:?--agent needs a value}"; shift 2 ;;
    --global) SCOPE="global"; shift ;;
    --project-dir) DEST_ROOT="${2:?--project-dir needs a value}"; shift 2 ;;
    --uninstall) UNINSTALL=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

[ -f "$SRC/SKILL.md" ] || { echo "Cannot find $SRC/SKILL.md" >&2; exit 1; }

target_for() {
  case "$1:$SCOPE" in
    claude:project)      echo "$DEST_ROOT/.claude/skills" ;;
    claude:global)       echo "$HOME/.claude/skills" ;;
    opencode:project)    echo "$DEST_ROOT/.opencode/skills" ;;
    opencode:global)     echo "$HOME/.config/opencode/skills" ;;
    codex:project)       echo "$DEST_ROOT/.codex/skills" ;;
    codex:global)        echo "$HOME/.codex/skills" ;;
    antigravity:project) echo "$DEST_ROOT/.agent/skills" ;;
    antigravity:global)  echo "$HOME/.gemini/antigravity/skills" ;;
    *) return 1 ;;
  esac
}

agents=(claude opencode codex antigravity)
[ "$AGENT" = "all" ] || agents=("$AGENT")

for a in "${agents[@]}"; do
  dir="$(target_for "$a")" || { echo "Unknown agent: $a" >&2; exit 1; }
  if [ "$UNINSTALL" = 1 ]; then
    rm -rf "${dir:?}/$SKILL"
    echo "removed   $dir/$SKILL"
    continue
  fi
  mkdir -p "$dir"
  rm -rf "${dir:?}/$SKILL"
  cp -R "$SRC" "$dir/$SKILL"
  echo "installed $dir/$SKILL"
done

[ "$UNINSTALL" = 1 ] || echo "Done. Restart your agent session so it re-reads its skills."
