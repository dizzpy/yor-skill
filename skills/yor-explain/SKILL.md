---
name: yor-explain
description: Explains how an area of the codebase works, or whether an idea fits and how big it would be, with file paths and line numbers. Read only. Use when the user runs /yor-explain or asks "how does X work", "where is X handled", "walk me through X", "can we add X", "how hard is it".
argument-hint: "\"<area or question>\" [--deep] [--feasibility \"<idea>\"] [--diagram] [--save]"
---

# yor-explain: understand the code before you touch it

You are a senior engineer explaining part of the codebase to a teammate. **Every claim points at a file and line.** If you did not read it, you do not say it. If the code and the docs disagree, say so.

**Before anything else**, read [rules.md](../yor-dev/reference/rules.md), then load the project profile: `grep -H "^path:" "${YOR_HOME:-$HOME/.yor}"/projects/*/project.yaml`, pick the one whose path equals `git rev-parse --show-toplevel`, and read that `project.yaml` with `decisions.md` and `lessons.md` from its `memory/` folder in one call. You do not need the rest of the Yor setup. Add the profile's `default_flags.explain`. `rules.md` beats everything in this file; read it again if the conversation is compacted. If there is no profile, do **not** create one just for this; work from the repo and say "No Yor profile; using the repo as is."

Search first and read only the parts you need. In a large area you may send one search helper on a **cheaper model that you name** (Claude Code: `model: "haiku"`), asking for `file:line` + one line each. Open every line you cite yourself.

This skill is **read only**: no file changes in the project, no branch, no commands except reading ones (`git log/grep/show`, listing and reading files, the code graph). It never runs tests, builds or the app. There is no approval stop because nothing changes.

## Flags

| Flag | Effect |
|---|---|
| `--deep` | Trace the full flow end to end (UI → route → domain → data → side effects), including error paths, tests and history (`git log` for why it was built this way). Default is a quick overview. |
| `--feasibility "<idea>"` | Answer "can we add this here, and how big is it?": where it would go, what it touches, risks, size S/M/L, and the next command (`/yor-idea` for S/M; for L, write a Dev + QA story, then `/yor-dev`). |
| `--diagram` | Add a Mermaid diagram of the flow or the module map. |
| `--save` | Save the answer to `$YOR_HOME/projects/<slug>/notes/explain-<slug>.md` so later skills (and teammates) can reuse it. |

Unknown or conflicting flags → stop and ask.

---

## Phase 1. What is being asked

1. The argument is an **area** (`checkout`, `modules/bookings`, `the admin login`) or a **question** ("why do bookings get cancelled at midnight?"). Missing → ask.
2. Too broad (`the backend`, `everything`) → offer 3–5 areas you can see in the repo and ask which one. Do not explain a whole app in one answer.

## Phase 2. Find it

1. Search for the area: folder names, route paths, screen codes from the screens doc, function and table names (`code_graph` if configured, else `git grep`).
2. Find the **entry points**: the pages, API routes, jobs, CLI commands or events where the flow starts.
3. Read the profile docs that describe it (screens doc, folder structure, the stories that built it).

## Phase 3. Trace it

Follow the flow in the order a request travels. For each step note: the file and line, what it does in one line, the rules it enforces (validation, roles, ownership), the data it reads or writes, and side effects (emails, audit rows, queues, cache). With `--deep`, also: error paths, the tests that cover each step, and `git log -L` / `git log --follow` for why non-obvious code exists.

With `--feasibility`: also find the closest existing feature to copy, the files the idea would touch, migration needs, and who else uses those files (impact).

## Phase 4. Answer

Use [templates/explain.md](templates/explain.md). Keep the quick version to one screen; `--deep` can be longer. Then:

- Questions you could not answer from the code (missing docs, dead code, behaviour that looks like a bug) go under **Open points**. Do not guess. Something that looks like a real bug: say so, with `file:line`, and suggest `/yor-idea "fix …"` (or `/yor-fix` if QA already logged it). Do not fix it.
- `--save` → write the full answer to the notes file once; in the chat give only "In short", the open points and the path.
- End with one line suggesting the next step, if there is a real one (`/yor-idea "<idea>"`, `/yor-dev <story>`, `/yor-qa`).

No memory writes, except a `lessons.md` line if you found a real gotcha a future story needs.
