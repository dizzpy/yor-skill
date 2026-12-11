# How <area> works

**Asked:** "<the question, exactly>" · **Repo:** `<branch>` @ `<short sha>` · **Flags:** <flags or none>

## In short
<3 to 5 plain sentences: what this area does, who uses it, and the one rule that matters most>

## Where it starts
| Entry point | Type | File |
|---|---|---|
| `<url / route / job / command>` | page / API / job / CLI / event | `<file>:<line>` |

## How it flows
1. **<step>**: <what happens> (`<file>:<line>`)
2. **<step>**: <what happens> (`<file>:<line>`)
3. …

<With --diagram:>
```mermaid
flowchart LR
  A[<entry>] --> B[<step>] --> C[<step>]
```

## Rules it enforces
| Rule | Where |
|---|---|
| <validation / role / ownership / business rule> | `<file>:<line>` |

## Data
| Table / store | Read or write | Notes |
|---|---|---|
| `<table>` | read / write | <columns that matter, indexes> |

## Side effects
- <emails, audit rows, queues, cache, external APIs, or "none">

## Tests that cover it
- `<test file>`: <what it covers> · Gaps: <what has no test>

## Gotchas
- <things that surprise people: hidden defaults, time zones, caching, order of checks>

## Built by
- <stories or commits that built or changed this area, if found>

## Can we add "<idea>"? (only with --feasibility)
- **Where it would go:** `<files>`, copying the pattern in `<closest existing feature>`
- **What it touches:** <files, routes, tables> · **Also used by:** <impact>
- **Migration:** none / additive / destructive ⚠
- **Risks:** <security, data, performance>
- **Size:** S / M / L
- **Next:** `/yor-idea "<idea>"` (S/M), or write a Dev + QA story and run `/yor-dev` (L)

## Open points
- <what the code could not answer, code that disagrees with the docs, anything that looks like a bug (`file:line`)>
