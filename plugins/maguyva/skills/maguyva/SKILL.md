---
name: maguyva
description: Effective use of the Maguyva code-intelligence MCP tools. Use when planning a multi-step codebase investigation (blast radius, architecture mapping, PR review beyond the diff, onboarding to unfamiliar code, cross-repo questions), when unsure which Maguyva tool fits a question, or when Maguyva tools fail (auth errors, connection problems, repository not found, stale results). Not needed for a single obvious search.
---

# Maguyva Code Intelligence

Maguyva indexes your repositories and answers codebase questions through semantic, symbol, structural, and dependency-graph search — one query spans the whole repo instead of scanning files.

The index covers more than source: markdown, YAML, and config files are indexed too. Search docs, ADRs, and configs through the same tools — don't restrict a query to source files and miss the governance docs or config that answer it.

## Tool Selection

| Need | Tool |
|------|------|
| Unsure where to start; natural-language question | `intelligent_search` — auto-routes to the right search |
| Conceptual "how does X work" / "where is the logic for Y" | `semantic_search` |
| Where a named symbol is defined and referenced | `find_symbol` |
| What calls this / what does this use | `dependency_search` |
| Blast radius before changing shared code | `analyze_dependencies` — `include_metrics: true` adds per-symbol refactor-risk ratings |
| Find all by shape (async functions, subclasses of X, calls to Y, decorator Z) | `structural_search` |
| Repo-wide text search (exact, regex, typo-tolerant fuzzy) | `text_pattern_search` |
| Starting work in an unfamiliar area | `get_task_context` — one call bundles code, symbols, dependencies; seed with `seed_file_paths` when you already know anchor files |
| File contents from a *different* indexed repo, or a branch not on local disk | `get_file` |
| Which repos are indexed; exact slug format | `repository_context` |
| Usage guidance or deterministic compute (hashing, date math, regex test) | `ask_maguyva` |

## When Local Tools Win

| Need | Use instead |
|------|-------------|
| File path known and in your working tree | local `Read` — instant, reflects unsaved edits; prefer over `get_file` |
| Exact string in a known directory | local `Grep` |
| Files by name pattern | `Glob` |

## Caveats

- **Never search for secrets.** Env files (`.env*`) are gitignored, so they are **not indexed** — querying Maguyva for an API key or secret *value* never finds it *and* transmits that value to an external endpoint where it may be logged. Use local `Grep`/`Read` on disk for anything in an env file.
- **Always pass `repository`.** Include it on every tool call — the slug the SessionStart hook names for the current repo, or another indexed repo's slug to target that one. `repository_context(action: "list")` lists all. Omitting it falls back to a session-wide default header that can resolve to the wrong repo (`Namespace resolution failed` errors, or worse, silently querying the wrong repo).

## Staleness Caveat

The index reflects the **last indexed commit**, not your working tree. Never query Maguyva about files you edited in this session — it will return the pre-edit version. Use Maguyva for the unchanged repo; use local `Read` for your diff. If results look outdated repo-wide, see troubleshooting.md.

## Deeper Material (read when needed)

- `recipes.md` — multi-tool playbooks: blast radius, PR review, onboarding, architecture map, dead code, cross-repo
- `reference.md` — parameter details: branch addressing, pagination, analysis types, search modes, structural filters
- `troubleshooting.md` — auth failures, repository not found, stale results, missing tools
- `ask_maguyva(operation: "guidance")` with no query — brief per-tool help topics from the server
