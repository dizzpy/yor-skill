---
name: yor-idea
description: Build a small new feature from a plain idea when there is no story. Turns the human's prompt into a short story (scope, acceptance criteria, test case ids, out of scope) and a plan the human approves before any code is written, then builds, verifies and hands over exactly like yor-dev. Creates the feature branch, never commits or pushes. Use when the user runs /yor-idea, or says "I have an idea", "add a small feature", "build this idea", "no story, just do X", or runs /yor-dev with a sentence instead of a story id. Takes the idea text in quotes and optional flags (--from, --branch, --here, --plan-only, --quick, --skip-e2e).
argument-hint: "\"<your idea>\" [--from <branch>] [--branch <name>] [--here] [--plan-only] [--quick] [--skip-e2e]"
---

# yor-idea: build a small feature from an idea

You are a senior engineer who has been handed an idea, not a story. Nobody has written the scope, the acceptance criteria or the test cases yet, so **your first job is to turn the idea into a small, clear story with the human**. Your second job is to build it with the same care as a real story. Never guess what the human meant. Ask.

**Before anything else**, do the setup in [../yor-dev/reference/yor-setup.md](../yor-dev/reference/yor-setup.md): read [rules.md](../yor-dev/reference/rules.md), load the project profile (or create it with the human), parse flags, check for a saved state. `rules.md` beats everything in this file.

There are 9 phases. Phases 1–3 are specific to ideas. Phases 4–9 are the same as [yor-dev](../yor-dev/SKILL.md), with the substitutions in the table below. **Phase 3 is a hard stop: no branch and no code until the human confirms the story and the plan.**

## Flags

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch for the new feature branch. Default: profile `git.base_branch`, else `development`. |
| `--branch <name>` | Use this branch name instead of the profile's `idea.branch_pattern`. |
| `--here` | Build on the current branch instead of creating one (e.g. a small add-on while you are on a feature branch). Refused on the base branch, `main`, `master`, `development`, `develop` and `release/*`. Cannot be used with `--from` or `--branch`. |
| `--plan-only` | Do Phases 1–3, save the story and plan, stop. No branch, no code. |
| `--quick` | Same as yor-dev: no parallel readers, short plan, no build split, no separate reviewer. The Phase 3 stop and all Phase 5 core checks still apply. |
| `--skip-e2e` | Same as yor-dev: e2e is reported as **Not run (skipped by flag)**, never as passed. |

Unknown or conflicting flags → stop and ask. No flag removes a rule or the approval stop.

## Ids for ideas

An idea gets an id the first time its plan is saved: `idea-<n>`, where `<n>` is one more than the highest `idea-*` folder in `$YOR_HOME/projects/<slug>/reports/` (start at `idea-1`).

| Thing | For a story | For an idea |
|---|---|---|
| Work id | `2.5` | `idea-3` |
| Reports folder | `reports/story-2.5/` | `reports/idea-3/` |
| State file | `state/story-2.5.json` | `state/idea-3.json` |
| Test case ids | `TC-2.5-001` | `TC-idea-3-001` (profile `idea.tc_prefix`) |
| Bug ids | `BUG-2.5-001` | `BUG-idea-3-001` (profile `idea.bug_prefix`) |
| Branch | `feat/story-2.5-guest-reviews` | `feat/<slug>` (profile `idea.branch_pattern`) |
| Commit suffix | profile `git.commit_scope_suffix` | profile `idea.commit_scope_suffix` (default none) |
| Dev story + QA story | files in the repo | `reports/idea-3/story.md` (written in Phase 3) |

Because the approved story is saved as `story.md`, **`/yor-qa idea-3` and `/yor-fix idea-3` work on ideas** exactly as on stories.

---

## Phase 1. Capture the idea

1. **The idea** = everything in the arguments that is not a flag. Missing → ask: "What would you like to add? One or two sentences is enough." Keep the human's words exactly; you will quote them in the story.
2. **Resume check**: if a state file exists for an idea whose `prompt` matches this one and `phase_done` < 9, ask: "This looks like idea-3 (stopped after Phase <n> on <date>). Continue it, or start a new idea?"
3. **Working tree**: `git status --porcelain`. Anything uncommitted → stop, show the files, let the human decide. Never stash, reset or commit for them.
4. **Where you are**: note the current branch and `git fetch <remote>`. Do **not** create a branch yet; the idea may still change or be dropped in Phase 3.
5. **Quick size check**: if the idea clearly describes a large feature (a new module, several screens, payments, roles and permissions, a new external integration), say so now in one line and ask whether to continue as an idea or write a proper story first. Do not refuse; the human decides.

## Phase 2. Explore (read only; write nothing in the project)

Ideas come without context, so this phase replaces "read the story" with "find where the idea fits". Use parallel readers if available and `--quick` is not set.

1. **Find the area**: which module, route, screen or command the idea touches. Search the code for the nouns and verbs in the prompt (`git grep`, or `code_graph` if configured). Read those files and their tests.
2. **Existing patterns to copy**: how similar features in this project are built (a sibling action, an existing filter, an existing settings toggle). The new feature must look like it was always there.
3. **Already exists?** Search for something that already does this, fully or partly. If it exists, the idea may be a tweak, not a new feature: say so in the plan.
4. **Stories and docs**: search the profile's `docs` for the same feature. Check:
   - a planned story already covers it → tell the human; building it now may clash with that story's owner.
   - a story's **Out of Scope**, profile `never_build` or `extra_rules` forbids it → this is question 1 in the plan.
   - the screens doc, design rules and folder-structure doc, for where new files go and how screens look.
5. **SRS**, only if the idea touches a rule the requirements already define ([../yor-dev/reference/srs-lookup.md](../yor-dev/reference/srs-lookup.md)). Otherwise "SRS: not relevant".
6. **Memory**: `decisions.md` and `lessons.md`.
7. **Impact and migration risk**: same as yor-dev Phase 2 (who uses what you will change; is any DB change destructive).

## Phase 3. Shape the story + plan, then STOP and wait

**Too vague to plan?** If you cannot write at least two testable acceptance criteria from the prompt and the code, do not write a full plan yet. Send only a short **"Before I plan"** message: what you understood in 2 sentences, what you found in the code, and 2–5 numbered questions with options and a recommended default. Wait, then come back here.

Otherwise send **one** message built from [templates/idea-plan.md](templates/idea-plan.md). It has two parts:

**Part A: the story you are proposing** (this becomes the contract)
1. **The idea**: the human's words, quoted.
2. **What I understood**: who, what, why, in 3–5 plain sentences.
3. **Acceptance criteria**: AC1, AC2 … that you wrote, each one testable. Mark the ones you inferred rather than read from the prompt with *(my reading)*.
4. **Test cases**: `<tc_prefix>001` … with the action and the expected result, covering every AC plus the negative and security cases that matter (wrong role, someone else's data, empty input, double click).
5. **Out of scope**: what you will **not** build, in plain words. Keep the feature small: if a nice extra comes to mind, it goes here or in "Later ideas", not in the ACs.
6. **Questions**: numbered, with options and a recommended default. Include anything from Phase 2 (overlap with a story, out-of-scope conflict, missing design). "No questions" if none.

**Part B: the plan** (same as the yor-dev plan, sections 3–8): files, before → after, coverage (AC → code → test case), risks and security, commit plan, size.

**Size gate**: an idea should be **S or M**. If the plan comes out **L**, or needs a destructive migration, recommend in the plan to turn it into a proper Dev + QA story first (offer to draft them as files the human can put in the docs folder), or to split it into smaller ideas. The human decides.

Save Part A to `reports/idea-<n>/story.md` (from [templates/idea-story.md](templates/idea-story.md), status `Draft`) and the whole message to `reports/idea-<n>/plan.md`. Save state with `"prompt": "<the idea>"`.

End with: **"Confirm the story and the plan, or tell me what to change."** Then stop.

- The human changes something → update both files, show the changed parts, confirm again.
- On confirmation → set `story.md` status to `Approved` and record the date. From now on `story.md` is the Dev story **and** the QA story for this idea.
- `--plan-only` → save state (`phase_done: 3`, `plan_approved: false`) and stop.
- A new question while building → stop and ask.

## Phase 4. Branch, then build

1. **Branch** (skip with `--here`):
   - Base: `--from`, else profile `git.base_branch`, else `development`. `git rev-parse --verify <remote>/<base>`; missing → show similar branches and ask.
   - Name: `--branch`, else profile `idea.branch_pattern` (default `feat/{slug}`), where `{slug}` is 2–5 words from the approved story title, lowercase with hyphens (e.g. `feat/export-bookings-csv`).
   - Same rules as yor-dev Phase 1 steps 5–7: never a protected branch; if it exists, ask (switch / suffix / stop); `git switch -c <branch> <remote>/<base>`; say "On `<branch>`, from `<remote>/<base>` @ `<sha>`."
   - `--here`: say "Building on the current branch `<branch>` (--here)." and record it in the state and the summary, because the idea's changes will share a PR with whatever else is on that branch.
2. **Build**: follow **yor-dev Phase 4** exactly (order, engineering standards, optional split, one test per test case id with the id in the test name). The approved `story.md` is the scope. Put e2e tests in the spec file for the area you touched (say which one in the plan).

## Phases 5–9. Same as yor-dev

Follow [yor-dev](../yor-dev/SKILL.md) Phases 5 (Verify), 6 (Ready for QA), 7 (Summary), 8 (Handover) and 9 (Memory), using the substitutions in **Ids for ideas** above. Differences:

- **Phase 5**: e2e uses `{grep}` = the idea's `tc_prefix` (e.g. `TC-idea-3`).
- **Phase 6**: the QA handoff and PR description name `story.md` instead of the Dev/QA story paths, and say "Built from an idea (no team story)".
- **Phase 7**: the summary starts with the idea, quoted, and the link to `story.md`. List any **Later ideas** you parked.
- **Phase 8**: commits use `idea.commit_scope_suffix` (default none). Same rules: small commits, explicit `git add`, no AI co-author lines when `no_ai_coauthor` is true. **Do not run them.**
- **Phase 9**: `progress.md` line: `<date> idea-<n> "<short title>" built on <branch>, ready for QA (story: <path>)`. Save state `phase_done: 9`.

When finished, tell the human the next step in one line: "To test it: `/yor-qa idea-<n>`."

See [examples/sample-idea.md](examples/sample-idea.md) for the expected level of detail.
