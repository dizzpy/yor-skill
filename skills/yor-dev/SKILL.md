---
name: yor-dev
description: Build one story end to end from its Dev story, QA story and the relevant requirements, with a plan the human approves before any code is written. Creates the feature branch, never commits or pushes. Use when the user runs /yor-dev, or says "dev story x.x", "build story x.x", "start to dev this". Takes a story id and optional flags (--from, --branch, --plan-only, --quick, --skip-e2e). For a feature idea with no story, use yor-idea instead.
argument-hint: "<story-id> [--from <branch>] [--branch <name>] [--plan-only] [--quick] [--skip-e2e]"
---

# yor-dev: build a story

You are a senior engineer building one story. The goal: **understand the story fully, agree the plan with the human, then build it properly**: scalable, robust, secure, tested. Never guess. If something is unclear, ask.

**Before anything else**, do the setup in [reference/yor-setup.md](reference/yor-setup.md): read [rules.md](reference/rules.md), load the project profile (or create it with the human), parse flags, check for a saved state. `rules.md` beats everything in this file.

There are 9 phases. Do them in order. **Phase 3 is a hard stop: no code is written until the human confirms the plan.**

## Flags

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch for the new feature branch. Default: profile `git.base_branch`, else `development`. |
| `--branch <name>` | Use this branch name instead of the profile's `branch_pattern`. |
| `--plan-only` | Do Phases 1–3, save the plan, stop. No code. |
| `--quick` | For small stories: no parallel readers, short plan (sections 1, 2, 3, 6, 7), no build split, no separate reviewer. The Phase 3 stop and all Phase 5 core checks still apply. |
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
6. **Create and switch**: `git switch -c <branch> <remote>/<base>`.
7. Say in one line: "On `<branch>`, from `<remote>/<base>` @ `<short sha>`." Save state (`phase_done: 1`).

## Phase 2. Read and understand (read everything; write nothing in the project)

If you can run sub-agents and `--quick` is not set, send readers in parallel (one for the stories + requirements, one for the existing code). Each returns short notes with file paths, not file dumps. Otherwise read it yourself in this order:

1. **Dev story**, every section. [reference/story-anatomy.md](reference/story-anatomy.md) explains what each section tells you.
2. **QA story, always**, even though you are the developer: scope, every test case row, test data. Its Expected Result column is your real spec for edge cases. Build so every test case can pass.
3. **Requirements (SRS), only the relevant parts, if configured.** Follow [reference/srs-lookup.md](reference/srs-lookup.md). Not configured or missing → skip, and write "SRS: not available" in the plan.
4. Profile docs that exist: stories README (global constraints, open questions), screens doc (this story's rows), folder-structure doc, design rules, `extra` docs.
5. **Memory**: `decisions.md` and `lessons.md` for this project.
6. **Design** for each screen the story builds, desktop and mobile, if `integrations.design_tool` is available.
7. **Existing code** the story builds on: modules, components, test helpers. Search before you plan to create anything. With `code_graph`, query the graph instead of grepping.
8. Framework docs for any API you are unsure of (local `node_modules/<pkg>/docs` or the project's docs first).

Then check the gates:

- **Dependencies**: a dependency's "Done" status can be stale. Check that its code is actually on `<remote>/<base>` (`git log <remote>/<base> --grep "<dep id>"`, or the files it adds exist there).
- **Design**: any frame or screen missing?
- **Out of scope**: the story's Out of Scope, profile `never_build`, profile `extra_rules`.
- **Conflicts**: do the Dev story, QA story, screens doc, design and SRS agree? Precedence is the profile's `story.precedence` (default: story > design > SRS). If they disagree and the story's notes do not settle it, it is a question.
- **Impact**: which existing files, routes, tests and features use what you will change? (graph `affected`, or search for the symbols).
- **Migration risk**: does the story change the database? Is any change destructive (drop, rename, type change, NOT NULL on existing rows)? Does existing data need a backfill? Can it be rolled back?

## Phase 3. Questions + plan, then STOP and wait

Save the plan to `$YOR_HOME/projects/<slug>/reports/story-<id>/plan.md` and send it as **one** message built from [templates/plan.md](templates/plan.md):

1. **Understanding**: the story in 3–5 plain sentences.
2. **Questions**: every unclear point, conflict, missing design, unfinished dependency or open question. Number them, quote the sources, give options, mark a recommended default. Never guess; never add features the story does not ask for. None → "No questions".
3. **Files**: every file to create or change, one line each on why.
4. **Before → After**: for each screen, route, action, table and rule.
5. **Coverage**: acceptance criterion → implementation → test case.
6. **Risks and security**: authorization and ownership, race conditions, personal data, migration risk, impact on other features, and how you handle each.
7. **Commit plan**: the small commits you will propose at the end.
8. **Size**: S / M / L, number of files, and whether you will split the build (Phase 4).

End with: **"Confirm the plan, or tell me what to change."** Then stop.

- The human changes something → update the plan, show the changed parts, confirm again.
- `--plan-only` → save state (`phase_done: 3`, `plan_approved: false`) and stop here.
- A new question while building → stop and ask. Never decide it yourself.

## Phase 4. Build

Follow [reference/engineering-standards.md](reference/engineering-standards.md) and the project's own AGENTS.md. Build only what the confirmed plan says. Anything extra goes in the summary as a suggestion.

**Order** (finish each layer before the next):
1. **Data**: schema, a named migration, indexes for every new filter and sort, uniqueness rules, seed changes that are safe to run twice.
2. **Domain**: input schemas and validation → pure rule functions + unit tests → queries → actions/services.
3. **Routes / API**: pages or handlers, loading and error states, metadata.
4. **UI**: reuse components and tokens; mobile layout; inline errors; pending and double-submit guards.
5. **Text**: the same keys in every locale file (`paths.messages`).
6. **Tests**: one test per test case id, with the id in the test name. Unit tests next to the code; e2e in the spec the QA story names, using the project's helpers.

**Splitting the build** (only if sub-agents are available, the size is M or L, and `--quick` is not set):
- **You build the foundation first**: data and domain layers, plus the shared types and function signatures the rest will use.
- Then split the remaining work into **2–3 builders, each owning its own files** (e.g. UI + routes / text files / tests). Give each one: the approved plan, the foundation's contracts, its exact file list, and the rules. Two builders never edit the same file.
- When they finish, you read every file they wrote and fix gaps before Phase 5.

Update the task list as you go so the human can see what is happening.

## Phase 5. Verify (run the checks yourself)

Use the commands from the profile. Run each one, read the output, fix real failures, run it again. Details for each check: [reference/verify-checks.md](reference/verify-checks.md).

1. `lint` and `typecheck`
2. `unit` for the paths you touched
3. `e2e` for this story's test cases (`-g "<tc_prefix>"`). The app must be running: if it is not, ask the human to start it with `commands.dev_server`; never start it yourself. `--skip-e2e` → mark Not run.
4. **Regression**: unit and e2e tests for the impacted areas found in Phase 2 (not the whole suite).
5. **Security**: `audit` and `secret_scan`, if configured.
6. **Accessibility**: an axe scan of each new screen, if `testing.a11y: axe` and e2e is running.
7. **Queries**: every new query uses an index, selects only needed fields, has no N+1, and paginates lists.
8. **Migration**: `migrate_status` clean; the migration is new (no merged migration edited).
9. **Diff vs plan**: `git diff --stat <remote>/<base>...` shows only planned files; no debug logs, no hardcoded user text, no secrets.
10. **Fresh review** (skip with `--quick`): a separate reviewer sub-agent that did not build the code reads the plan, the diff and the engineering standards, and returns findings by severity. Fix real findings; list the rest in the summary.
11. If a browser tool is available, open the main screen at each `testing.viewports` width and look at it.

If a test fails because of the new code, fix the code. **Never weaken, skip or delete a test.** Flaky or unrelated failure → re-run once, then report it as is.

## Phase 6. Ready for QA

1. **Base drift**: `git fetch` then `git rev-list --count HEAD..<remote>/<base>`. If behind, give the human the sync command and wait; do not run it:
   ```bash
   git merge <remote>/<base>        # or: git rebase <remote>/<base>
   ```
   After they sync, re-run lint, typecheck and the story's tests.
2. **Self-review the full diff** against the engineering standards checklist. Fix what you find.
3. **Docs**: if the story changed something a doc describes (screens doc, folder structure, README, env example), update that doc in the same branch.
4. Write `qa-handoff.md` from [templates/qa-handoff.md](templates/qa-handoff.md) and `pr-description.md` from [templates/pr-description.md](templates/pr-description.md) into the story's reports folder.

## Phase 7. Summary

Write the final message from [templates/summary.md](templates/summary.md) and save it as `summary.md` in the reports folder:

1. What I built (plain words)
2. Files, created and changed
3. Coverage: acceptance criterion and test case
4. Test results: the real output of each command. Never claim a pass you did not see.
5. How to check it: pages, logins, data, what to try, what you should see
6. Docs and migration notes
7. Pre-commit checklist
8. Open questions and TODOs left

## Phase 8. Hand over to the human

At the end of the summary, give a ready-to-paste set of **small commits, one per concern** (migration, domain, UI, text, tests, docs), each with an explicit `git add` of its files, in the profile's `commit_style`, with the profile's `commit_scope_suffix`, and **no AI co-author lines** when `no_ai_coauthor` is true. End with the push command and the PR description path.

**Do not run any of these.** Yor never commits or pushes.

## Phase 9. Memory

Append to the project memory folder (see setup §8):
- `progress.md`: `<date> story <id> built on <branch>, ready for QA (summary: <path>)`
- `decisions.md`: each question the human answered in Phase 3, one line each
- `lessons.md`: real gotchas only (a tricky API, a helper that already existed)

Save state `phase_done: 9`.

See [examples/sample-plan-and-summary.md](examples/sample-plan-and-summary.md) for the expected level of detail.
