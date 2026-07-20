#!/bin/sh

# headersHelper for the maguyva MCP server: emits the X-Maguyva-Default-Repo
# header so the server can resolve "the current repo" when a tool call omits
# the `repository` argument (its precedence #2). Without it, a key that can
# reach more than one indexed repo errors on every omit-`repository` call.
#
# Claude Code runs this once per connection and merges its JSON output with the
# static `headers` in .mcp.json. Auth stays static there, so if this helper
# can't resolve a slug it degrades to today's behavior rather than breaking the
# connection.
#
# Project dir comes from $CLAUDE_PROJECT_DIR (exported to MCP subprocesses), not
# from a substituted arg — substitution inside the headersHelper field is not
# documented, the env export is. Slug detection is shared with the hooks via
# repo-slug.sh; its whitelist excludes quotes/backslashes, so the slug is
# JSON-safe without escaping.
#
# Never fall back to the spawn cwd: it is not the project dir (observed
# resolving the harness config dir's git remote, which poisoned the static
# header for the entire session). No default beats a wrong default — the
# skill and hooks instruct passing `repository` explicitly regardless.

if [ -z "$CLAUDE_PROJECT_DIR" ]; then
  printf '{}\n'
  exit 0
fi

# Resolve before cd: a relative $0 would dangle once the cwd changes.
helper_dir=$(cd "$(dirname "$0")" && pwd) || { printf '{}\n'; exit 0; }

cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || { printf '{}\n'; exit 0; }

. "$helper_dir/lib/repo-slug.sh"

if [ -n "$slug" ]; then
  printf '{"X-Maguyva-Default-Repo":"%s"}\n' "$slug"
else
  printf '{}\n'
fi
