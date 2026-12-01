# Changelog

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
