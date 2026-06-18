# Maguyva agent plugins

Maguyva is a code-intelligence MCP server: indexed semantic, graph, and structural search over your
repositories, so your agent reaches for one indexed query instead of repo-wide grepping.

This repo is the canonical home for Maguyva's agent integrations:

- **A plugin** for **Claude Code** and **Codex** — bundles the MCP server connection, a usage skill,
  and session-start guidance, installed from a marketplace.
- **A shared skill** (`plugins/maguyva/skills/maguyva/`) authored to the open
  [Agent Skills standard](https://agentskills.io) — consumed unchanged by OpenCode, Cursor,
  VS Code/Copilot, Gemini CLI, Cline, and other skills-compatible agents.
- **An installer** (`install-skill.sh`) that drops the skill into any agent's skill directory.

> **Migrating from `maguyva/claude-code-plugin`?** That marketplace still works but is frozen.
> Re-point at this repo: `/plugin marketplace add maguyva/agent-plugins` then
> `/plugin install maguyva@maguyva`.

## Prerequisites

- A Maguyva account and an API key, created in the [maguyva.ai](https://maguyva.ai) dashboard.
- The repositories you want to explore must be indexed in Maguyva.
- The API key in your environment as `MAGUYVA_API_KEY`.
- On Windows: Git for Windows — the hooks are POSIX shell scripts and run under Git Bash.

## Install

### Claude Code

```
/plugin marketplace add maguyva/agent-plugins
/plugin install maguyva@maguyva
export MAGUYVA_API_KEY='<your key>'
```

Add `--scope project` to both commands to commit the plugin to the repo's `.claude/settings.json`
so teammates get it automatically.

### Codex

```
codex plugin marketplace add maguyva/agent-plugins
# then open /plugins in Codex to install "maguyva"
export MAGUYVA_API_KEY='<your key>'
```

The same plugin folder carries a Codex manifest (`.codex-plugin/plugin.json`) — Codex reads the
shared skill and hooks. See [Codex notes](#codex-notes) for two known limitations vs. Claude Code.

### OpenCode

OpenCode reads the skill natively and supports remote MCP. Add the MCP server to `opencode.json`
(project) or `~/.config/opencode/opencode.json` (global):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "maguyva": {
      "type": "remote",
      "url": "https://maguyva.tools/mcp",
      "oauth": false,
      "headers": { "Authorization": "Bearer {env:MAGUYVA_API_KEY}" }
    }
  }
}
```

Then install the skill:

```
curl -fsSL https://maguyva.tools/install-skill.sh | sh -s -- --client opencode
```

### Cursor / VS Code / Gemini CLI / Cline / other skills-compatible agents

Add the MCP server using your agent's config (see the Maguyva dashboard for the per-client snippet),
then install the shared skill:

```
curl -fsSL https://maguyva.tools/install-skill.sh | sh -s -- --client cursor
```

`--client` accepts `cursor`, `vscode`, `gemini`, `cline`, or `agents` (the generic
`~/.agents/skills` path most agents read). Pass `--mcp` to also print that client's MCP snippet.

## The skill installer

`install-skill.sh` downloads the skill folder (no git required) and writes it to the chosen agent's
skill directory:

| Client | Skill directory |
|--------|-----------------|
| `claude` | `~/.claude/skills/maguyva` |
| `opencode` | `~/.config/opencode/skills/maguyva` |
| `codex`, `cursor`, `vscode`, `gemini`, `cline`, `agents` | `~/.agents/skills/maguyva` |

Prefer not to pipe to a shell? Clone and copy manually:

```
git clone --depth 1 https://github.com/maguyva/agent-plugins /tmp/maguyva
mkdir -p ~/.agents/skills && cp -R /tmp/maguyva/plugins/maguyva/skills/maguyva ~/.agents/skills/
```

## Repo layout

```
.claude-plugin/marketplace.json        Claude Code marketplace catalog
.agents/plugins/marketplace.json       Codex marketplace catalog
plugins/maguyva/
  .claude-plugin/plugin.json           Claude manifest  → .mcp.json
  .codex-plugin/plugin.json            Codex manifest   → mcp.codex.json, hooks/hooks.json
  .mcp.json                            Claude MCP config (http + headersHelper)
  mcp.codex.json                       Codex MCP config (url + bearer_token_env_var)
  hooks/                               shared session-start + plan-mode hooks (POSIX shell)
  skills/maguyva/                      the single canonical skill (SKILL.md + references)
install-skill.sh                       skill installer for non-plugin agents
```

The skill and hooks are **single-sourced** — every harness references the same files; nothing is copied.

## Codex notes

Codex deliberately mirrors Claude Code's plugin format, so the same plugin works, with two caveats:

1. **No dynamic default-repo header.** Claude Code runs `hooks/default-repo-header.sh` as an MCP
   `headersHelper` to send `X-Maguyva-Default-Repo` automatically. Codex MCP has no `headersHelper`
   equivalent, so on a key that can reach multiple indexed repos, pass the `repository` argument
   explicitly. The session-start hook still injects the detected repo slug into context, so the agent
   knows which slug to pass.
2. **No plan-mode hook.** The `enter-plan-mode.sh` hook keys on Claude Code's `EnterPlanMode` tool,
   which Codex doesn't emit; the matcher simply never fires. Session-start guidance still applies.

These shapes (the bundled HTTP `.mcp.json` form, the marketplace `policy` fields) should be verified
against a live Codex install — they follow the documented schema but Codex's plugin system is new.
