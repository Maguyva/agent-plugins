# Reference

Compact parameter reference.

## Repository and Branch Addressing

| Form | Meaning |
|------|---------|
| omit `repository` | Session's current repository (auto-detected) |
| `repository: "owner/repo"` | Explicit repo, default branch |
| `repository: "owner/repo:branch"` | Explicit repo and branch |
| `branch: "feature-x"` | Branch override, combinable with any `repository` form |

## Pagination

| Parameter | Use |
|-----------|-----|
| `limit` | Max results per call |
| `offset` | Skip N results (numeric paging) |
| `cursor` | Opaque cursor from a previous response (preferred where returned) |

## `analysis_type` (dependency_search)

| Value | Answers |
|-------|---------|
| `dependencies` | What does this symbol use? (outgoing) |
| `dependents` | What uses this symbol? (incoming) |
| `centrality` | Most-depended-on symbols in the repo |
| `modules` | Module-level dependency structure |
| `impact_radius` | Multi-hop blast radius of a change |
| `orphans` | Symbols with no incoming references |

## `graph_view`

`dependency` (default), `type`, `data_flow`, `control_flow` — selects which relationship graph metrics and traversal use.

## Text Search Modes (text_pattern_search)

| Mode | Behavior |
|------|----------|
| `exact` | Literal substring match (default) |
| `regex` | Regular-expression match |
| `fuzzy` | Typo-tolerant; tune with `threshold` (0-1, higher = stricter) |

`search_scope` targets `content`, `symbols`, or `files`. The `files` index is trigram-only — `mode: "exact"` and `mode: "regex"` error there. Use `mode: "fuzzy"` to match filenames, or `search_scope: "content"` for exact/regex over file contents.

## Structural Search Filters (structural_search)

| Filter | Finds |
|--------|-------|
| `preset` | Shortcut: `functions`, `classes`, `methods`, `variables`, `imports` |
| `node_type` | AST node kind, e.g. `function_definition`, `class_definition` |
| `base_class` | Classes extending a given base |
| `decorator` | Definitions carrying a decorator |
| `callee_name` | Every call to a named function |
| `has_modifier` | Modifier match: `export`, `async`, `static`, etc. |
| `name_pattern` | Symbol name wildcard or regex |

Filters combine; e.g. `has_modifier: "async"` + `decorator: "tool"` finds async decorated functions.
