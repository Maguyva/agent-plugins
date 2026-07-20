# Reference

Compact parameter reference.

## Repository and Branch Addressing

| Form | Meaning |
|------|---------|
| omit `repository` | Session's default repo (auto-detected) — avoid: detection can resolve the wrong repo; pass the slug explicitly |
| `repository: "owner/repo"` | Explicit repo, default branch |
| `repository: "owner/repo:branch"` | Explicit repo and branch |
| `branch: "feature-x"` | Branch override, combinable with any `repository` form |

## Pagination

| Parameter | Use |
|-----------|-----|
| `limit` | Max results per call |
| `cursor` | Opaque cursor from `pagination.next_cursor` — the paging mechanism; pass it unchanged with the query and filters unchanged |
| `offset` | Deprecated compatibility shim — prefer `cursor` |

## `analysis_type` (dependency_search)

| Value | Answers |
|-------|---------|
| `dependencies` | What does this symbol use? (outgoing) |
| `dependents` | What uses this symbol? (incoming) |
| `centrality` | Most-depended-on symbols in the repo |
| `orphans` | Symbols with no incoming references |

`modules` and `impact_radius` are no longer accepted values — for multi-hop blast radius use `analyze_dependencies` (the dedicated tool).

## `graph_view`

Selects which relationship family metrics and traversal use:

| View | Edge types | Question |
|------|-----------|----------|
| `dependency` (default) | CALL, IMPORT, EXPORTS, REFERENCE, INSTANTIATES | What calls/imports this? |
| `type` | INHERITS_FROM, IMPLEMENTS, OVERRIDE, DECORATES, OF_TYPE | What breaks in the type hierarchy? |
| `data_flow` | READS, WRITES, ASSIGNS_TO | Who reads/writes this state? |
| `control_flow` | CONTROL_FLOW, THROWS, CATCHES | What error paths touch this? (sparse — absent metrics may be legitimate) |

## Refactor Risk (analyze_dependencies)

`include_metrics: true` adds a per-symbol `refactor_risk` block — `low`/`medium`/`high` derived from articulation-point status, bridge count, and k-core in the selected `graph_view`. `high` means the symbol is a cut-point bridging many edges: plan a staged migration, not a drive-by refactor.

## Seeding (get_task_context)

`seed_file_paths` (≤10) and `seed_symbol_ids` (≤20) pin the context bundle to files/symbols you already know are central — ranked ahead of keyword-derived seeds. Seeded files contribute indexed content even when they define no symbols (docs, config). Omit both for keyword-only behavior.

## Text Search Modes (text_pattern_search)

| Mode | Behavior |
|------|----------|
| `exact` | Literal substring match (default) |
| `regex` | Regular-expression match |
| `fuzzy` | Typo-tolerant; tune with `threshold` (0-1, higher = stricter) |

`search_scope` targets `content`, `symbols`, or `files`. The `files` and `symbols` scopes are fuzzy-only — `mode: "exact"` and `mode: "regex"` error there. Exact and regex run on `content` scope, where they grep the full file corpus; fuzzy content mode searches the bounded semantic-chunk corpus, so exact/regex see more of the repo than fuzzy.

## Structural Search Filters (structural_search)

| Filter | Finds |
|--------|-------|
| `preset` | Shortcut: `functions`, `classes`, `methods`, `variables`, `imports` — the reliable cross-language browse |
| `node_type` | AST node kind — **grammar-specific per language**: TS/JS use `function_declaration` / `arrow_function` / `class_declaration`; Python uses `function_definition` / `class_definition`. The wrong grammar's name returns 0, not an error |
| `base_class` | Classes extending a given base |
| `decorator` | Definitions carrying a decorator |
| `callee_name` | Every call to a named function |
| `definition_name` | Definitions by exact name |
| `has_modifier` | Modifier match (`export`, `async`, `static`) — also grammar-dependent; observed matching nothing for `async` on a TypeScript index, so verify with `preset` first before trusting a 0 |
| `name_pattern` | Symbol name wildcard or regex |
| `relationship` | For `parent_child` queries: `parent` (default) or `ancestor` — use `ancestor` for class methods nested under a class body/block |

Filters combine; e.g. `preset: "methods"` + `decorator: "tool"` finds decorated methods.
