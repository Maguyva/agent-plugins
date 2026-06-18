# Recipes

Multi-tool playbooks. Each assumes the repository is indexed; pass `repository: "owner/repo"` explicitly when working outside the auto-detected repo.

## Refactor Blast Radius

Before touching shared code:

1. `find_symbol(symbol_name: "processPayment")` — confirm the definition and reference count.
2. `analyze_dependencies(target: "processPayment", direction: "incoming", depth: "deep")` — the multi-hop tree of everything that would be affected.

The result sizes the change: a handful of callers means refactor freely; dozens across modules means plan a staged migration.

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

## Cross-Repo Questions

Answer questions about another indexed repo without cloning it:

1. `repository_context(action: "list")` — exact slugs of every repo you can query.
2. Any search tool with `repository: "owner/other-repo"` — e.g. `intelligent_search(query: "how are jobs claimed", repository: "acme/pipeline-worker")`.
3. `get_file(file_path: "src/worker.ts", repository: "acme/pipeline-worker")` for specific files.

## Architecture Map

Find the load-bearing code in an unfamiliar repo:

1. `dependency_search(analysis_type: "centrality")` — most-depended-on symbols.
2. `dependency_search(analysis_type: "modules")` — module-level dependency structure.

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
