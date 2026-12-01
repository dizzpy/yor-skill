# Yor setup: rules, profile, folders, flags

Every Yor skill (`yor-dev`, `yor-qa`, `yor-fix`) starts with this. Do it silently and fast; only speak when something is missing.

## 1. Yor home

`YOR_HOME` = the environment variable if set, else `~/.yor`.

```
$YOR_HOME/
└── projects/<slug>/
    ├── project.yaml
    ├── reports/story-<id>/      plan.md, summary.md, qa-handoff.md, pr-description.md,
    │                            qa-report-<id>.md, bugs-<id>.md, fix-<bug>.md
    ├── state/story-<id>.json    phase checkpoints
    └── memory/                  decisions.md, lessons.md, progress.md, flaky-tests.md
```

## 2. Rules

Read [rules.md](rules.md) (in this folder, `yor-dev/reference/rules.md`) in full. It ships with the skills, so it is always there. If it is missing, the install is broken: stop and say "Yor rules not found; reinstall yor-skill (all three skills together)." Then read the profile's `extra_rules`. Obey both for the whole run.

## 3. Find the project profile

1. `root=$(git rev-parse --show-toplevel)`. Not a git repo → stop and say so.
2. Look through `$YOR_HOME/projects/*/project.yaml` for one whose `path` equals `root`.
3. Found → load it. The project's `AGENTS.md` / `CLAUDE.md` / `DESIGN.md` also apply; the profile tells you where docs live.
4. Not found → **create one with the human** (never guess):
   - Look first: read `package.json` scripts (or `Makefile`, `pyproject.toml`), list `docs/`, check `git branch -r` for the base branch, find test config files.
   - Propose a filled profile based on [project.example.yaml](project.example.yaml) (in this folder), mark every value you inferred with `# guessed`, and ask the human to confirm or correct in one message.
   - Write it to `$YOR_HOME/projects/<slug>/project.yaml` only after they confirm.

Empty values mean "not configured". Skip that step and say so in the plan or summary ("SRS: not configured"). Never invent a command.

## 4. QA scratch folder (the only Yor folder inside a project)

Playwright scripts must run inside the repo to use its config and helpers. So QA scripts and screenshots go in `paths.qa_scratch` (default `.yor-qa/`). Before writing there, make sure the folder name is in `.git/info/exclude` (create the line if missing). That file is local to the clone and never committed, so `git status` stays clean.

## 5. Flags

Parse flags from the arguments. Add the profile's `default_flags` for this skill first; flags typed by the human override them.

- Unknown flag → stop and list the valid ones.
- Conflicting flags → stop and ask which one wins.
- No flag can switch off `rules.md` or an approval stop.
- Write the final flags at the top of the plan and the summary: `Flags: --from main --quick`.

## 6. State and resume

After each phase, write `$YOR_HOME/projects/<slug>/state/story-<id>.json`:

```json
{
  "skill": "yor-dev",
  "story": "2.5",
  "branch": "feat/story-2.5-guest-reviews",
  "base": "development",
  "base_sha": "a1b2c3d",
  "flags": ["--quick"],
  "phase_done": 3,
  "plan_approved": true,
  "updated": "2026-12-01T16:30:00+05:30"
}
```

When a skill starts and a state file exists for the same story with `phase_done` < last phase, tell the human: "Story 2.5 stopped after Phase 4 on <date>. Continue from Phase 5, or start again?" and wait.

## 7. Optional integrations

Use an integration only if the profile names it **and** its tools are available in this session. Otherwise fall back and say so once:

| Profile value | If available | Fallback |
|---|---|---|
| `design_tool: figma` | Figma MCP for each screen, desktop and mobile | Screens doc + story text; note "design not checked" |
| `browser_mcp: playwright` | Drive the app and look at screens | Playwright test screenshots only |
| `code_graph: graphify` | Query the graph (`query_graph`, `affected`) for impact and related code | `git grep` / file search |
| `memory_dir` | Read and write memory there | `$YOR_HOME/projects/<slug>/memory/` |

## 8. Memory (read at start, write at end)

At start, read `decisions.md` and `lessons.md` from the memory folder if they exist. Use them; they hold what the team already decided. Never read memory from another project.

At the end, append only things a future story needs (a decision the human made, a gotcha, a flaky test). One dated line each, with the story id. No personal data, no secrets, no long logs.
