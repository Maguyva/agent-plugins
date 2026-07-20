# Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Maguyva server shows "Failed to connect" in `/mcp` and `claude mcp list` | `MAGUYVA_API_KEY` not set in the session environment — the unexpanded `${MAGUYVA_API_KEY}` placeholder is sent and rejected by the endpoint | Set `MAGUYVA_API_KEY` (per project via direnv, or in shell config), then start a new session. |
| Maguyva server shows "Failed to connect" and the env var is set (auth is checked at connect, so a bad key looks like a connection failure; the underlying response is 401) | Wrong or revoked API key | Re-check the key value in the maguyva.ai dashboard and update `MAGUYVA_API_KEY`. |
| Changed `MAGUYVA_API_KEY` but the old key still in use | The variable is read when the server starts at session start | Start a new session. With direnv: run `direnv allow` after editing `.envrc`, then start a new session. |
| Repository not found | Repo not indexed yet | Index it from the maguyva.ai dashboard, then retry. `repository_context(action: "list")` shows what is indexed. |
| `No repository specified and multiple are accessible` | Key has several indexed repos; no safe default | Pass `repository: "<owner>/<repo>"` explicitly. The SessionStart hook names the current slug; `repository_context(action: "list")` shows all. |
| `Namespace resolution failed for '<unexpected-owner>/<repo>'` on calls that omit `repository` | The session's default-repo header resolved from the wrong directory (multi-root workspace, or the helper ran outside the project dir); the header is computed once per connection and stays wrong all session | Pass `repository` explicitly on every call — the SessionStart hook names the right slug. A restart recomputes the header, but explicit `repository` is the reliable fix. |
| Stale or missing results | Recent commits not yet indexed | Trigger a reindex from the maguyva.ai dashboard. The index reflects the last indexed commit, not the working tree. |
| Maguyva tools not appearing | Plugin disabled or session predates install | Verify the plugin is enabled in `/plugin`, then restart the session. |
| Connection errors / timeouts | Endpoint unreachable | Check `/mcp` for server status. If `https://maguyva.tools/mcp` is reachable, suspect the API key (first two rows). |
| SessionStart hook fails every session on Windows | No POSIX shell available to run the hook | Install Git for Windows; the hook runs under Git Bash. |

Still stuck: `ask_maguyva(operation: "report_bug", query: "<short summary>", description: "<what happened>")` files it with the Maguyva team.
