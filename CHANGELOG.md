# Changelog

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
