#!/usr/bin/env bash
# Install privpub: link bin/pub into a folder on PATH and copy the agent skill.
#
#   ./install.sh                 link into ~/.local/bin, install the skill for Claude Code and Codex
#   PREFIX=/usr/local ./install.sh
#   ./install.sh --no-skill
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd -P)"
BIN_DIR="${PREFIX:-$HOME/.local}/bin"
skill=1
[ "${1:-}" = "--no-skill" ] && skill=0

mkdir -p "$BIN_DIR"
if [ -e "$BIN_DIR/pub" ] && [ "$(readlink "$BIN_DIR/pub" 2>/dev/null || true)" != "$ROOT/bin/pub" ]; then
  echo "install: $BIN_DIR/pub already exists and is not privpub. Move it away first." >&2
  exit 1
fi
ln -sf "$ROOT/bin/pub" "$BIN_DIR/pub"
echo "linked $BIN_DIR/pub -> $ROOT/bin/pub"
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) echo "note: add $BIN_DIR to your PATH" ;; esac

if [ "$skill" = 1 ]; then
  for dir in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
    [ -d "$(dirname "$dir")" ] || continue
    if [ -e "$dir/pub-publish" ] && [ ! -L "$dir/pub-publish" ] && [ ! -f "$dir/pub-publish/.privpub" ]; then
      echo "skip: $dir/pub-publish exists and was not installed by privpub"
      continue
    fi
    mkdir -p "$dir/pub-publish"
    cp "$ROOT/skills/pub-publish/SKILL.md" "$dir/pub-publish/SKILL.md"
    : > "$dir/pub-publish/.privpub"
    echo "installed skill: $dir/pub-publish"
  done
fi

command -v wrangler >/dev/null || echo "note: install wrangler (npm i -g wrangler), then run: wrangler login"
echo "next: pub init --project <name> --site https://docs.example.com"
