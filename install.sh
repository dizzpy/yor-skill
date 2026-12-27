#!/usr/bin/env bash
# yor-skill installer (macOS / Linux; on Windows use install.ps1)
#
# Without cloning:
#   curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash
#   curl -fsSL .../install.sh | bash -s -- --target opencode
#
# From a clone:
#   ./install.sh                     copy skills to ~/.claude/skills (read by Claude Code AND OpenCode)
#   ./install.sh --target opencode   copy to ~/.config/opencode/skills instead
#   ./install.sh --target agents     copy to ~/.agents/skills instead
#   ./install.sh --link              symlink instead of copy (for editing the skills; clone only)
#   ./install.sh --ref v0.1.0        install a tag or branch (curl mode; default main)
#   ./install.sh --uninstall         remove the yor-* skills (keeps ~/.yor)
#
# It never edits your agent's settings files.

set -euo pipefail

YOR_REPO="${YOR_REPO:-dizzpy/yor-skill}"
YOR_REF="${YOR_REF:-main}"
YOR_HOME="${YOR_HOME:-$HOME/.yor}"
TARGET="claude"
MODE="copy"
ACTION="install"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --link) MODE="link"; shift ;;
    --ref) YOR_REF="${2:-}"; shift 2 ;;
    --uninstall) ACTION="uninstall"; shift ;;
    -h|--help) sed -n '2,16p' "${BASH_SOURCE[0]:-/dev/null}" 2>/dev/null || echo "See README"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

case "$TARGET" in
  claude)   SKILLS_DIR="$HOME/.claude/skills" ;;
  opencode) SKILLS_DIR="$HOME/.config/opencode/skills" ;;
  agents)   SKILLS_DIR="$HOME/.agents/skills" ;;
  *) echo "Unknown target: $TARGET (use claude, opencode or agents)" >&2; exit 1 ;;
esac

SKILLS=(yor-dev yor-idea yor-qa yor-fix yor-explain)

if [[ "$ACTION" == "uninstall" ]]; then
  for s in "${SKILLS[@]}"; do
    if [[ -e "$SKILLS_DIR/$s" || -L "$SKILLS_DIR/$s" ]]; then
      rm -rf "${SKILLS_DIR:?}/$s"
      echo "removed $SKILLS_DIR/$s"
    fi
  done
  echo "Kept $YOR_HOME (your profiles, reports and memory)."
  exit 0
fi

# Where are the files? Next to this script (clone), or download them (curl | bash).
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/skills/yor-dev/SKILL.md" ]]; then
  REPO_DIR="$SCRIPT_DIR"
else
  if [[ "$MODE" == "link" ]]; then
    echo "--link needs a cloned repo." >&2; exit 1
  fi
  command -v curl >/dev/null || { echo "curl is required." >&2; exit 1; }
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  echo "Downloading $YOR_REPO@$YOR_REF …"
  curl -fsSL "https://codeload.github.com/$YOR_REPO/tar.gz/$YOR_REF" | tar -xz -C "$TMP"
  REPO_DIR="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  [[ -f "$REPO_DIR/skills/yor-dev/SKILL.md" ]] || { echo "Download did not contain the skills." >&2; exit 1; }
fi

mkdir -p "$SKILLS_DIR" "$YOR_HOME/projects"

for s in "${SKILLS[@]}"; do
  src="$REPO_DIR/skills/$s"
  dst="$SKILLS_DIR/$s"
  if [[ -e "$dst" || -L "$dst" ]]; then
    rm -rf "${dst:?}"
  fi
  if [[ "$MODE" == "link" ]]; then
    ln -s "$src" "$dst"
  else
    cp -R "$src" "$dst"
  fi
  echo "skill     -> $dst ($MODE)"
done

# Keep a copy of the guards next to your Yor data, so you can merge them later.
mkdir -p "$YOR_HOME/guards"
cp "$REPO_DIR"/guards/* "$YOR_HOME/guards/"
echo "guards    -> $YOR_HOME/guards/"

cat <<EOF

Done.

Next:
  1. Hard guards (recommended). Review, then merge one into your agent settings:
       Claude Code: $YOR_HOME/guards/claude-code.settings.json  -> ~/.claude/settings.json
       OpenCode:    $YOR_HOME/guards/opencode.permissions.json  -> ~/.config/opencode/opencode.json
  2. Optional, Claude Code only, needs Node.js: shorten long passing test output.
     Merge $YOR_HOME/guards/claude-code.output-filter.json into ~/.claude/settings.json
  3. Open a project and run /yor-dev <story-id> --plan-only (or /yor-idea "<your idea>"
     --plan-only when there is no story). The first run creates
     $YOR_HOME/projects/<slug>/project.yaml by asking you a few questions.
EOF
