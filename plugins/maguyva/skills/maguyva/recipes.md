# Recipes

Multi-tool playbooks. Each assumes the repository is indexed; pass `repository: "owner/repo"` explicitly on every call (auto-detection can resolve the wrong repo).

## Refactor Blast Radius

Before touching shared code:

1. `find_symbol(symbol_name: "processPayment")` — confirm the definition and reference count.
2. `analyze_dependencies(target: "processPayment", direction: "incoming", depth: "deep", include_metrics: true)` — the multi-hop tree of everything affected, plus a per-symbol `refactor_risk` rating (`low`/`medium`/`high` from articulation-point, bridge-count, and k-core analysis).
3. When the risk is of a specific kind, re-scope with `graph_view`: `"type"` for what breaks in the inheritance hierarchy, `"data_flow"` for who reads/writes the state, `"control_flow"` for error paths (sparse view).

The result sizes the change: a handful of callers at `low` risk means refactor freely; a `high`-risk articulation point bridging dozens of edges means plan a staged migration.

## PR Review Beyond the Diff

The diff shows what changed; it does not show who depends on it. Per changed symbol:

1. `dependency_search(target: "<symbol>", analysis_type: "dependents", direction: "incoming")` — callers the diff doesn't show.
2. Check whether those callers' assumptions still hold under the change.

Catches contract breaks that line-by-line review misses.

## Onboarding to Unfamiliar Code

One call instead of N sequential searches:

```
get_task_context(task_description: "add rate limiting to the webhook endpoint")
```

Returns relevant code chunks, symbols, and dependencies in one bundle — the context you would otherwise assemble from five separate queries.

Already know some anchor files? Seed them so they outrank keyword-derived guesses:

```
get_task_context(task_description: "...", seed_file_paths: ["src/app/api/webhooks/github/route.ts"])
```

Seeded files contribute content even when symbol-free (docs, config); `seed_symbol_ids` does the same for symbols you already hold IDs for.

## Cross-Repo Questions

Answer questions about another indexed repo without cloning it:

1. `repository_context(action: "list")` — exact slugs of every repo you can query.
2. Any search tool with `repository: "owner/other-repo"` — e.g. `intelligent_search(query: "how are jobs claimed", repository: "acme/pipeline-worker")`.
3. `get_file(file_path: "src/worker.ts", repository: "acme/pipeline-worker")` for specific files.

## Architecture Map

Find the load-bearing code in an unfamiliar repo:

1. `dependency_search(analysis_type: "centrality")` — most-depended-on symbols.
2. `find_symbol(high_impact: true, include_metrics: true)` — browse high-impact symbols by graph metrics (omit `symbol_name` to browse; test/fixture paths are excluded by default).

High-centrality symbols are where changes are riskiest and where reading pays off most.

## Dead-Code Hunt

```
dependency_search(analysis_type: "orphans")
```

Symbols with no incoming references — candidates for deletion. Verify against dynamic dispatch and external entry points before removing.

## Deterministic Compute

Skip throwaway scripts for hashing, base64, date math, regex testing, UUIDs:

```
ask_maguyva(operation: "evaluate", query: "sha256('payload')")
ask_maguyva(operation: "evaluate", query: "regex('^v\\d+', 'v2-api')")
```

Over 50 functions; `ask_maguyva(operation: "evaluate", query: "catalog()")` lists them.
