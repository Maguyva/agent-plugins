#!/bin/sh

# Discard the event JSON on stdin so the hook never blocks waiting on it.
cat >/dev/null 2>&1 || true

# Derive $slug from the git `origin` remote (shared with session-start.sh).
. "$(dirname "$0")/lib/repo-slug.sh"

# The native plan-mode workflow steers Phase-1 exploration to Explore subagents.
# Ride that mandate rather than competing with it: keep using Explore, but redirect
# the agents' tool-of-choice from repo-wide Grep to the maguyva MCP tools. Delegating
# the search keeps the orchestrator's context clean while maguyva spans the whole repo.
if [ -n "$slug" ]; then
  context="Plan mode is active. The plan-mode workflow steers Phase-1 exploration to Explore subagents — keep using them, but instruct each Explore agent to use the maguyva MCP tools internally instead of repo-wide Grep, since this repository (\`$slug\`) is indexed in Maguyva: intelligent_search for 'how does X work', find_symbol for definitions and references, semantic_search for conceptual queries. Delegating the search to Explore keeps the orchestrator's context clean while one maguyva query spans the whole repo. For a single targeted lookup you can query the maguyva tools directly. Instruct each agent to pass repository: \`$slug\` explicitly on every maguyva call — default-repo detection can resolve to the wrong repo. Have each Explore agent invoke the maguyva skill before its first maguyva call — it covers tool selection and when local Read/Grep (not get_file) beat maguyva."
else
  context="Plan mode is active. The plan-mode workflow steers Phase-1 exploration to Explore subagents — keep using them, and if this repository is indexed in Maguyva, instruct each Explore agent to use the maguyva MCP tools internally (start with intelligent_search) instead of repo-wide Grep, passing the repo slug as repository: on every call. Delegating the search keeps the orchestrator's context clean. Have each Explore agent invoke the maguyva skill before its first maguyva call."
fi

printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$context"
exit 0
