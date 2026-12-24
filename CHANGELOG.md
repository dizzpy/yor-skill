# Changelog

## 0.3.0 — 2026-12-22

**Fixed**

- The final checks of `yor-dev` and `yor-idea` looked at an empty diff. They compared commits only, and Yor never commits. The plan check, debug-code search, migration check and fresh review now see uncommitted and new files, and an empty diff counts as a failure
- The secret scan had the same gap. **Update your existing profiles:** `secret_scan: "gitleaks stdin --no-banner --redact"`. Yor now reports a scan that reads commits only as *Not run*
- The base branch sync is now suggested after the commit commands, because `git rebase` refuses uncommitted work
- Rules: `git fetch` works with any remote name, and `gh pr checkout` (used by `yor-qa`) is allowed on a clean tree

**Cheaper runs**

- Phases 4–9 moved to `yor-dev/reference/build-and-handover.md`, read only after you approve the plan. `yor-idea` no longer loads `yor-dev`
- Every file is linked directly from its skill, grouped so each group is read in one call. Examples are for people; the skills no longer load them
- Full logs go to `~/.yor/projects/<slug>/logs/`; the agent reads the exit code, the last lines and the failures
- `yor-qa` writes a separate manual test guide only when there are more than 3 manual checks
- Plans, summaries and QA reports are written once, to a file. The chat gets the short version: every question, every check that did not pass, the bugs, and the commit commands
- Search helpers use a named cheaper model. The fresh review stays on your main model and gets paths, not pasted diffs
- Setup takes two commands, and state is saved at key points only
- Shorter descriptions, which are loaded in every session

**Added**

- `install.ps1` for Windows
- `yor-dev` and `yor-idea` offer to skip the separate reviewer when the work is small (`confirm quick`)
- Guards block `gh pr merge` and `gh pr close`
- Optional Claude Code hook that shortens long output of passing tests (`guards/claude-code.output-filter.json`)
- `default_flags.fix` in the profile
- `rules.md` is read again after a long conversation is compacted
- `scripts/check.sh`

## 0.2.0 — 2026-12-11

- New skill `yor-idea`: build a small feature from a plain prompt when there is no story. It turns the idea into a mini story (acceptance criteria, test case ids, out of scope, questions) and a plan, stops for approval, creates the branch only after approval, then runs yor-dev Phases 4–9. Flags `--from`, `--branch`, `--here`, `--plan-only`, `--quick`, `--skip-e2e`
- Idea ids (`idea-1` …): the approved story is saved as `reports/idea-<n>/story.md`, so `/yor-qa idea-<n>` and `/yor-fix idea-<n>` work on ideas
- `/yor-dev` with a sentence instead of a story id hands over to `yor-idea`
- Profile: new `idea` section (`branch_pattern`, `tc_prefix`, `bug_prefix`, `commit_scope_suffix`) and `default_flags.idea`
- New skill `yor-explain`: read-only walkthrough of how an area of the code works, with `file:line` for every step; `--feasibility` answers "can we add X, and how big is it?". Flags `--deep`, `--feasibility`, `--diagram`, `--save`
- Installer installs five skills

## 0.1.0 — 2026-12-01

First public version.

- `yor-dev`: 9 phases (setup and branch, read, plan + approval, build with optional split, verify, ready for QA, summary, handover, memory); flags `--from`, `--branch`, `--plan-only`, `--quick`, `--skip-e2e`
- `yor-qa`: 8 phases with regression, security probes, accessibility and NFR checks, exit criteria tied to real runs; flags `--retest`, `--only`, `--full-regression`, `--no-visual`
- `yor-fix`: reproduce-first bug fixing with approval; flags `--all-open`, `--severity`, `--plan-only`
- `rules.md`: always-on rules (git read/branch only, no destructive actions, secrets, scope, truth)
- Project profile (`project.yaml`) kept outside the repo in `~/.yor`
- Guards for Claude Code and OpenCode
- `install.sh` for macOS / Linux, works from a clone or via `curl | bash`
- `rules.md` and the profile template ship inside `yor-dev/reference/`, so `npx skills add` installs work too
