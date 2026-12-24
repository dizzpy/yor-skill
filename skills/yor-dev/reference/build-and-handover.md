# Phases 4–9: build, verify, hand over

Used by `yor-dev` and `yor-idea`. Read this **only after the human has approved the plan**. The files named here are linked in the Files table of the skill you are running.

For an idea, use the ids, prefixes and folders from yor-setup.md §1, and read `story.md` wherever this file says Dev story or QA story.

## Phase 4. Build

First set `plan_approved: true` in the state file. Then follow `engineering-standards.md` and the project's own AGENTS.md. Build only what the confirmed plan says. Anything extra goes in the summary as a suggestion.

**Order** (finish each layer before the next):
1. **Data**: schema, a named migration, indexes for every new filter and sort, uniqueness rules, seed changes that are safe to run twice.
2. **Domain**: input schemas and validation → pure rule functions + unit tests → queries → actions/services.
3. **Routes / API**: pages or handlers, loading and error states, metadata.
4. **UI**: reuse components and tokens; mobile layout; inline errors; pending and double-submit guards.
5. **Text**: the same keys in every locale file (`paths.messages`).
6. **Tests**: one test per test case id, with the id in the test name. Unit tests next to the code; e2e in the spec the QA story names, using the project's helpers.

**Splitting the build** (only if sub-agents are available, the size is M or L, and `--quick` is not set):
- **You build the foundation first**: data and domain layers, plus the shared types and function signatures the rest will use.
- Then split the remaining work into **2–3 builders, each owning its own files** (e.g. UI + routes / text files / tests). Give each one the **paths** of the approved plan and `rules.md`, the foundation's contracts, and its exact file list. Two builders never edit the same file.
- When they finish, you read every file they wrote and fix gaps before Phase 5.

Update the task list as you go so the human can see what is happening. Save state (`phase_done: 4`).

## Phase 5. Verify (run the checks yourself)

Run every check in `verify-checks.md`, in order. Read the result, fix real failures, run it again.

If a test fails because of the new code, fix the code. **Never weaken, skip or delete a test.** Flaky or unrelated failure → re-run once, then report it as is.

Save state (`phase_done: 5`).

## Phase 6. Ready for QA

1. **Self-review the full change** (the diff command in `verify-checks.md`) against `engineering-standards.md`. Fix what you find and re-run the checks it affects.
2. **Docs**: if the story changed something a doc describes (screens doc, folder structure, README, env example), update that doc in the same branch.
3. **Base drift**: `git fetch <remote>` then `git rev-list --count HEAD..<remote>/<base>`. If behind, add the sync step to the handover **after** the commit commands, because git refuses to rebase (and may refuse to merge) while work is uncommitted:
   ```bash
   git merge <remote>/<base>        # or: git rebase <remote>/<base>
   ```
   Tell the human to re-run lint, typecheck and the story's tests after they sync, or to ask you to.
4. Write `qa-handoff.md` and `pr-description.md` from their templates into the reports folder.

## Phase 7. Summary

Write `summary.md` in the reports folder from its template: the full record. Test results are the real output of each command. Never claim a pass you did not see.

## Phase 8. Hand over to the human

Send the **Chat message** at the end of the summary template. Do not paste the whole summary again; link to it.

The message ends with ready-to-paste **small commits, one per concern** (migration, domain, UI, text, tests, docs), each with an explicit `git add` of its files, in the profile's `commit_style`, with the profile's commit suffix, and **no AI co-author lines** when `no_ai_coauthor` is true. Then the push command and the PR description path.

**Do not run any of these.** Yor never commits or pushes.

## Phase 9. Memory

Before you send the message, append to the project memory folder in one command, and save state (`phase_done: 9`) with it:
- `progress.md`: `<date> story <id> built on <branch>, ready for QA (summary: <path>)`
- `decisions.md`: each question the human answered in Phase 3, one line each
- `lessons.md`: real gotchas only (a tricky API, a helper that already existed)
