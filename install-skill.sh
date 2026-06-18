#!/bin/sh
#
# Install the Maguyva agent skill into a coding agent's skill directory.
#
# The Maguyva skill is a single SKILL.md folder authored to the open Agent
# Skills standard (agentskills.io). Claude Code and Codex normally get it via
# the plugin marketplace; this installer is for every other skills-compatible
# agent (OpenCode, Cursor, VS Code/Copilot, Gemini CLI, Cline, and the rest).
#
# Served pinned at https://maguyva.tools/install-skill.sh. Run via:
#   curl -fsSL https://maguyva.tools/install-skill.sh | sh -s -- --client opencode
#
# Or audit-then-run (recommended):
#   curl -fsSL https://maguyva.tools/install-skill.sh -o install-skill.sh
#   less install-skill.sh && sh install-skill.sh --client opencode

set -eu

REPO="maguyva/agent-plugins"
REF="${MAGUYVA_SKILL_REF:-main}"   # the hosted copy pins this to a release tag
MCP_URL="https://maguyva.tools/mcp"
CLIENT=""
DO_MCP=0

usage() {
  cat <<EOF
Install the Maguyva agent skill.

Usage: install-skill.sh [--client <name>] [--mcp] [--ref <tag>]

  --client <name>  one of: claude codex opencode cursor vscode gemini cline agents
                   (default: agents — installs to ~/.agents/skills, the open-standard
                   path read by most skills-compatible agents)
  --mcp            also print the MCP server config snippet for the chosen client
  --ref <tag>      install from a specific git ref (default: $REF)
  -h, --help       show this help

Claude Code and Codex users: prefer the plugin instead —
  Claude Code:  /plugin marketplace add $REPO  then  /plugin install maguyva@maguyva
  Codex:        codex plugin marketplace add $REPO  then  /plugins
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --client) CLIENT="${2:-}"; shift 2 ;;
    --client=*) CLIENT="${1#*=}"; shift ;;
    --mcp) DO_MCP=1; shift ;;
    --ref) REF="${2:-}"; shift 2 ;;
    --ref=*) REF="${1#*=}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[ -n "$CLIENT" ] || CLIENT="agents"

case "$CLIENT" in
  claude)   SKILL_DIR="$HOME/.claude/skills" ;;
  opencode) SKILL_DIR="$HOME/.config/opencode/skills" ;;
  codex|cursor|vscode|gemini|cline|agents) SKILL_DIR="$HOME/.agents/skills" ;;
  *) echo "unknown client: $CLIENT" >&2; usage >&2; exit 2 ;;
esac

# --- fetch the skill folder from the repo tarball (no git required) -----------

TMP=$(mktemp -d 2>/dev/null) || { echo "mktemp failed" >&2; exit 1; }
trap 'rm -rf "$TMP"' EXIT INT TERM

TARBALL="https://codeload.github.com/$REPO/tar.gz/$REF"
echo "Downloading Maguyva skill ($REPO@$REF)…"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$TARBALL" -o "$TMP/src.tgz"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP/src.tgz" "$TARBALL"
else
  echo "need curl or wget on PATH" >&2; exit 1
fi

tar -xzf "$TMP/src.tgz" -C "$TMP"
SRC=$(find "$TMP" -type d -path '*/plugins/maguyva/skills/maguyva' -print | head -n1)
[ -n "$SRC" ] || { echo "skill folder not found in download" >&2; exit 1; }

mkdir -p "$SKILL_DIR"
rm -rf "$SKILL_DIR/maguyva"
cp -R "$SRC" "$SKILL_DIR/maguyva"
echo "✓ Installed the Maguyva skill to $SKILL_DIR/maguyva"

# --- optional: print the MCP config snippet for the client -------------------

if [ "$DO_MCP" -eq 1 ]; then
  echo
  echo "MCP server config for $CLIENT — set MAGUYVA_API_KEY in your environment, then add:"
  echo
  case "$CLIENT" in
    codex)
      printf '  [mcp_servers.maguyva]\n  url = "%s"\n  bearer_token_env_var = "MAGUYVA_API_KEY"\n' "$MCP_URL"
      echo "  (in ~/.codex/config.toml)"
      ;;
    opencode)
      printf '  "mcp": { "maguyva": { "type": "remote", "url": "%s", "oauth": false,\n    "headers": { "Authorization": "Bearer {env:MAGUYVA_API_KEY}" } } }\n' "$MCP_URL"
      echo "  (in opencode.json or ~/.config/opencode/opencode.json)"
      ;;
    vscode)
      printf '  "servers": { "maguyva": { "type": "http", "url": "%s",\n    "headers": { "Authorization": "Bearer ${env:MAGUYVA_API_KEY}" } } }\n' "$MCP_URL"
      echo "  (in .vscode/mcp.json)"
      ;;
    gemini)
      printf '  "mcpServers": { "maguyva": { "httpUrl": "%s",\n    "headers": { "Authorization": "Bearer $MAGUYVA_API_KEY" } } }\n' "$MCP_URL"
      echo "  (in .gemini/settings.json or ~/.gemini/settings.json)"
      ;;
    cline)
      printf '  "mcpServers": { "maguyva": { "type": "streamableHttp", "url": "%s",\n    "headers": { "Authorization": "Bearer $MAGUYVA_API_KEY" } } }\n' "$MCP_URL"
      ;;
    *)
      printf '  "mcpServers": { "maguyva": { "url": "%s",\n    "headers": { "Authorization": "Bearer $MAGUYVA_API_KEY" } } }\n' "$MCP_URL"
      ;;
  esac
fi
