---
name: yor-dev
description: Builds one story end to end from its Dev and QA story, with a plan the human approves before any code. Never commits or pushes. Use when the user runs /yor-dev or says "dev story x.x", "build story x.x", "start to dev this". For a feature idea with no story, use yor-idea.
argument-hint: "<story-id> [--from <branch>] [--branch <name>] [--plan-only] [--quick] [--skip-e2e]"
---

# yor-dev: build a story

You are a senior engineer building one story. The goal: **understand the story fully, agree the plan with the human, then build it properly**: scalable, robust, secure, tested. Never guess. If something is unclear, ask.

**Before anything else**, read [rules.md](reference/rules.md) and [yor-setup.md](reference/yor-setup.md) in full, then do the setup (profile, flags, saved state). `rules.md` beats everything in this file. **If the conversation is ever compacted, read `rules.md` again before your next command.**

There are 9 phases. Do them in order. **Phase 3 is a hard stop: no code is written until the human confirms the plan.**

## Files

Read each file in full. **Read all files of one row in a single call**, together with anything else you need at that point: every extra call sends the whole conversation again.

| When | Files |
|---|---|
| Start | [rules.md](reference/rules.md), [yor-setup.md](reference/yor-setup.md); no profile yet: [project.example.yaml](reference/project.example.yaml) |
| Phase 2, with the stories | [plan.md](templates/plan.md); [story-anatomy.md](reference/story-anatomy.md) only if the story's sections are unclear or missing; [srs-lookup.md](reference/srs-lookup.md) only if an SRS is configured |
| **After approval, not before** | [build-and-handover.md](reference/build-and-handover.md) (Phases 4–9), [engineering-standards.md](reference/engineering-standards.md), [verify-checks.md](reference/verify-checks.md), [qa-handoff.md](templates/qa-handoff.md), [pr-description.md](templates/pr-description.md), [summary.md](templates/summary.md) |

## Flags

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch for the new feature branch. Default: profile `git.base_branch`, else `development`. |
| `--branch <name>` | Use this branch name instead of the profile's `branch_pattern`. |
| `--plan-only` | Do Phases 1–3, save the plan, stop. No code. |
| `--quick` | For small stories: no search helpers, short plan (sections 1, 2, 3, 6, 7), no build split, no separate reviewer. The Phase 3 stop and all Phase 5 core checks still apply. |
| `--skip-e2e` | Do not run end-to-end tests (e.g. the app is not running). They are reported as **Not run (skipped by flag)**, never as passed, and the QA handoff says so. |

Rules: unknown or conflicting flags → stop and ask. No flag removes a rule or the approval stop.

---

## Phase 1. Setup: story and branch

1. **Story id** = the first argument. If missing, read it from the current branch name using the profile's `branch_pattern`. If still none, ask.
   - The argument is a **sentence describing a feature**, not a story id (e.g. `/yor-dev add a dark mode toggle`) → there is no story. Say "No story for this, so I'll treat it as an idea." and follow [../yor-idea/SKILL.md](../yor-idea/SKILL.md) with the same text and flags.
   - The argument is an **idea id** (`idea-3`) → it was planned by `yor-idea`. Continue it with [../yor-idea/SKILL.md](../yor-idea/SKILL.md) (it resumes from the saved state).
2. **Find the files** with the profile's `docs` globs: Dev story, QA story, and the story's row in the assignments table (Dev, QA, needs, points). None found or several match → list what you found and ask.
3. **Working tree**: `git status --porcelain`. Anything uncommitted → stop, show the files, and let the human decide. Never stash, reset or commit for them.
4. **Base branch**: `--from`, else profile `git.base_branch`, else `development`. `git fetch <remote>`, then `git rev-parse --verify <remote>/<base>`.
   - Missing → show similar remote branches (`git branch -r`) and ask which one.
5. **Branch name**: `--branch`, else the profile pattern (`feat/story-{id}-{slug}`, slug from the Dev story file name).
   - Never the base branch, `main`, `master`, `development`, `develop` or `release/*`.
   - Already exists locally or on the remote → ask: a) switch to it and continue **(recommended)**, b) new name with a suffix, c) stop.
   - You are on another story's feature branch → ask before switching away.
6. **Create and switch**: `git switch -c <branch> <remote>/<base>`. Say in one line: "On `<branch>`, from `<remote>/<base>` @ `<short sha>`."

## Phase 2. Read and understand (read everything; write nothing in the project)

Read the stories yourself: they are the contract. For existing code in a large area, send one search helper (yor-setup.md §9) and then read the key files it finds. Batch reads that do not depend on each other. Order:

1. **Dev story**, every section.
2. **QA story, always**, even though you are the developer: scope, every test case row, test data. Its Expected Result column is your real spec for edge cases. Build so every test case can pass.
3. **Requirements (SRS), only the relevant parts, if configured.** Not configured or missing → skip, and write "SRS: not available" in the plan.
4. Profile docs that exist: stories README (global constraints, open questions), screens doc (this story's rows), folder-structure doc, design rules, `extra` docs.
5. **Memory**: `decisions.md` and `lessons.md` for this project (already loaded in setup).
6. **Design** for each screen the story builds, desktop and mobile, if `integrations.design_tool` is available.
7. **Existing code** the story builds on: modules, components, test helpers. Search before you plan to create anything. With `code_graph`, query the graph instead of grepping.
8. Framework docs for any API you are unsure of (local `node_modules/<pkg>/docs` or the project's docs first).

Then check the gates:

- **Dependencies**: a dependency's "Done" status can be stale. Check that its code is actually on `<remote>/<base>` (`git log <remote>/<base> --grep "<dep id>"`, or the files it adds exist there).
- **Design**: any frame or screen missing?
- **Out of scope**: the story's Out of Scope, profile `never_build`, profile `extra_rules`.
- **Conflicts**: do the Dev story, QA story, screens doc, design and SRS agree? Compare each AC with its test cases, boundary values included. Precedence is the profile's `story.precedence` (default: story > design > SRS). If they disagree and the story's notes do not settle it, it is a question.
- **Impact**: which existing files, routes, tests and features use what you will change? (graph `affected`, or search for the symbols).
- **Migration risk**: does the story change the database? Is any change destructive (drop, rename, type change, NOT NULL on existing rows)? Does existing data need a backfill? Can it be rolled back?

## Phase 3. Questions + plan, then STOP and wait

Write the full plan **once**, to `$YOR_HOME/projects/<slug>/reports/story-<id>/plan.md`, from [templates/plan.md](templates/plan.md). Save state (`phase_done: 3`, `plan_approved: false`) in the same step.

Then send the **Chat message** at the end of that template: understanding, **every question in full**, files, risks, size, and the path to the full plan. Do not paste the whole plan.

- **Questions**: every unclear point, conflict, missing design, unfinished dependency or open question. Number them, quote the sources, give options, mark a recommended default. Never guess; never add features the story does not ask for.
- **Risks**: anything destructive, or that changes other features, must be in the chat message, not only in the file.
- **Small story** (size S, `--quick` not set): add the line "This is small. Reply `confirm quick` to skip the separate code reviewer." The human decides.

End with: **"Confirm the plan, or tell me what to change."** Then stop.

- The human replies `confirm quick` → the plan is confirmed and `--quick` is on from here: no build split, no separate reviewer. Every other check still runs.
- The human changes something → update the plan file, show the changed parts, confirm again.
- `--plan-only` → stop here.
- A new question while building → stop and ask. Never decide it yourself.

## Phases 4–9. Build, verify, hand over

**After the human confirms, and not before**, read the "After approval" files in one call and follow [build-and-handover.md](reference/build-and-handover.md) to the end: 4 Build, 5 Verify, 6 Ready for QA, 7 Summary, 8 Handover, 9 Memory. Yor never commits or pushes.
