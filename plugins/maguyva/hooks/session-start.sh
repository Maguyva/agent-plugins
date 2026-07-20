#!/bin/sh

# Discard the event JSON on stdin so the hook never blocks waiting on it.
cat >/dev/null 2>&1 || true

# Derive $slug from the git `origin` remote (shared with enter-plan-mode.sh).
. "$(dirname "$0")/lib/repo-slug.sh"

if [ -n "$slug" ]; then
  context="This repository is likely indexed in Maguyva as \`$slug\`.\nPass repository: \`$slug\` explicitly on every maguyva tool call (and have subagents do the same) — omitting it relies on server-side default-repo detection, which can resolve to the wrong repo in multi-root workspaces.\nFor codebase exploration — 'how does X work', 'where is Y handled', 'what calls Z' — delegate to Explore subagents and instruct them to use the maguyva MCP tools internally (start with intelligent_search) rather than repo-wide Grep; one maguyva query spans the whole indexed repo — docs, YAML, and config included, not just code — and routing the search through Explore keeps your context clean. For a single targeted lookup you already know how to find, query the maguyva tools directly.\nHave Explore agents invoke the maguyva skill before their first maguyva call — it covers tool selection, when local Read/Grep beat maguyva, caveats, and troubleshooting."
else
  context="If this repository is indexed in Maguyva, pass its slug as repository: on every maguyva tool call — repository_context(action: list) shows the indexed slugs; omitting it relies on default-repo detection, which can resolve to the wrong repo. Delegate codebase exploration to Explore subagents and instruct them to use the maguyva MCP tools internally (start with intelligent_search) rather than repo-wide Grep; one maguyva query spans the whole indexed repo — docs, YAML, and config included, not just code — and this keeps your context clean. For a single targeted lookup, query the maguyva tools directly.\nHave Explore agents invoke the maguyva skill first; it covers tool selection, when local Read/Grep beat maguyva, caveats, and troubleshooting."
fi

printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$context"
exit 0
