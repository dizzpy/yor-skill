# Yor setup: profile, folders, flags, output

Every Yor skill starts with this, except `yor-explain`, which is read only and has its own two-line setup. Do the setup silently and fast; only speak when something is missing.

## 1. Yor home

`YOR_HOME` = the environment variable if set, else `~/.yor`.

```
$YOR_HOME/
└── projects/<slug>/
    ├── project.yaml
    ├── reports/story-<id>/      plan.md, summary.md, qa-handoff.md, pr-description.md,
    │                            qa-report-<id>.md, bugs-<id>.md, manual-test-guide.md, fix-<bug>.md
    ├── reports/idea-<n>/        the same files, plus story.md (the approved idea story)
    ├── notes/                   saved yor-explain answers
    ├── state/story-<id>.json    phase checkpoints (state/idea-<n>.json for ideas)
    ├── logs/                    output of the last run of each command, overwritten every time
    └── memory/                  decisions.md, lessons.md, progress.md, flaky-tests.md
```

### Story ids and idea ids

Work comes in two kinds:

- **Story id** (matches the profile's `story.id_pattern`, e.g. `2.5`): the Dev story and QA story are files in the repo (profile `docs`). Folders: `reports/story-<id>/`, `state/story-<id>.json`. Prefixes: `story.tc_prefix`, `story.bug_prefix`.
- **Idea id** (`idea-<n>`, e.g. `idea-3`), created by `yor-idea`: there are no story files in the repo. The approved story lives at `$YOR_HOME/projects/<slug>/reports/idea-<n>/story.md` and is **both the Dev story and the QA story**. Folders: `reports/idea-<n>/`, `state/idea-<n>.json`. Prefixes: profile `idea.tc_prefix` and `idea.bug_prefix` (defaults `TC-{id}-` and `BUG-{id}-`, so `TC-idea-3-001`). There is no assignments row; the developer is `people.me` unless `story.md` says otherwise.

Wherever a skill writes `story-<id>` in a path, use `idea-<n>` for an idea. Wherever it says "Dev story" or "QA story", read `story.md` for an idea. If `story.md` is missing or its status is not `Approved`, stop and say: "idea-<n> has no approved story yet. Run `/yor-idea` to finish it."

## 2. Rules

`rules.md` is linked in the skill you are running. Read it **in full, before any other command**. If it is missing, the install is broken: stop and say "Yor rules not found; reinstall yor-skill (all five skills together)." Then obey the profile's `extra_rules` too, for the whole run.

**After the conversation is compacted, read `rules.md` again before your next command.** A summary may drop rules; the file does not.

## 3. Load everything in two calls

**Call 1**, find the project:

```bash
git rev-parse --show-toplevel && git branch --show-current && git status --porcelain | head -n 20
grep -H "^path:" "${YOR_HOME:-$HOME/.yor}"/projects/*/project.yaml
```

Not a git repo → stop and say so. The profile is the one whose `path` **equals** the repo root (not just starts with it; ignore a trailing comment, and `\` vs `/` on Windows).

**Call 2**, load the profile, memory and any saved state together:

```bash
cd "${YOR_HOME:-$HOME/.yor}/projects/<slug>" && cat project.yaml memory/decisions.md memory/lessons.md state/story-<id>.json 2>/dev/null; true
```

Files that do not exist yet are skipped; that is normal.

The project's `AGENTS.md` / `CLAUDE.md` / `DESIGN.md` also apply.

**No matching profile → create one with the human** (never guess):
- Look first: read `package.json` scripts (or `Makefile`, `pyproject.toml`), list `docs/`, check `git branch -r` for the base branch, find test config files.
- Propose a filled profile based on `project.example.yaml` (next to this file), mark every value you inferred with `# guessed`, and ask the human to confirm or correct in one message.
- Write it to `$YOR_HOME/projects/<slug>/project.yaml` only after they confirm.

Empty values mean "not configured". Skip that step and say so in the plan or summary ("SRS: not configured"). Never invent a command.

## 4. QA scratch folder (the only Yor folder inside a project)

Playwright scripts must run inside the repo to use its config and helpers. So QA scripts and screenshots go in `paths.qa_scratch` (default `.yor-qa/`). Before writing there, make sure the folder name is in `.git/info/exclude` (create the line if missing). That file is local to the clone and never committed, so `git status` stays clean.

## 5. Flags

Parse flags from the arguments. Add the profile's `default_flags` for this skill first; flags typed by the human override them.

- `default_flags` keys: `dev`, `idea`, `qa`, `fix`, `explain`. A missing key means none.
- Unknown flag → stop and list the valid ones.
- Conflicting flags → stop and ask which one wins.
- No flag can switch off `rules.md` or an approval stop.
- Write the final flags at the top of the plan and the summary: `Flags: --from main --quick`.

## 6. State and resume

Save state only where the skill says so (plan sent, build or tests done, checks done, end), in the same command as another write when you can. File: `$YOR_HOME/projects/<slug>/state/story-<id>.json` (or `state/idea-<n>.json`; ideas also store `"prompt": "<the idea text>"`):

```json
{ "skill": "yor-dev", "story": "2.5", "branch": "feat/story-2.5-guest-reviews", "base": "development", "base_sha": "a1b2c3d",
  "flags": ["--quick"], "phase_done": 3, "plan_approved": true, "updated": "2026-12-01T16:30:00+05:30" }
```

When a skill starts and a state file exists for the same story with `phase_done` < last phase, tell the human: "Story 2.5 stopped after Phase 4 on <date>. Continue from Phase 5, or start again?" and wait. When continuing, trust `git status` over the state file: work may have gone further than the last save.

## 7. Optional integrations

Use an integration only if the profile names it **and** its tools are available in this session. Otherwise fall back and say so once:

| Profile value | If available | Fallback |
|---|---|---|
| `design_tool: figma` | Figma MCP for each screen, desktop and mobile | Screens doc + story text; note "design not checked" |
| `browser_mcp: playwright` | Drive the app and look at screens | Playwright test screenshots only |
| `code_graph: graphify` | Query the graph (`query_graph`, `affected`) for impact and related code | `git grep` / file search |
| `memory_dir` | Read and write memory there | `$YOR_HOME/projects/<slug>/memory/` |

## 8. Memory (read at start, write at end)

`decisions.md` and `lessons.md` hold what the team already decided; use them. If one is over about 100 lines, read the newest 40 and search the rest for this story's area. Never read memory from another project.

At the end, append only things a future story needs (a decision the human made, a gotcha, a flaky test). One dated line each, with the story id. No personal data, no secrets, no long logs.

## 9. Keep output short

Command output is the biggest cost of a run, and it is sent again with every later step. Keep the full log in a file and bring back only the result.

**Tests, lint, types, builds, audits:**

```bash
L="${YOR_HOME:-$HOME/.yor}/projects/<slug>/logs"; mkdir -p "$L"
<command> > "$L/<check>.log" 2>&1; code=$?; tail -n 12 "$L/<check>.log"; echo "exit $code"
```

- **The exit code decides pass or fail**, not the text. Never pipe a check straight into `tail` or `grep`: that hides its exit code.
- Failed → read the failures only: `grep -niE "not ok|FAIL|✖|✗|✘|Error" "$L/<check>.log" | head -n 40`, then the lines around the one you are fixing. Never cut a failure you have not understood.
- Checks that do not depend on each other → one call.

**Reading code:** search first, then read the parts you need. `--stat` before a full diff. Do not re-read a file you just wrote or already have.

**Search helpers** (sub-agents, only if available, `--quick` is not set, and the area is large: more than about 10 files to look through): ask for `file:line` + one line each, at most about 30 lines, no file dumps. Use a **cheaper model and name it** (Claude Code: `model: "haiku"` on the Agent call), because an unnamed one uses your own expensive model. A helper only finds things: **you** read the stories and the key files yourself before you plan.

**Reports:** write each one once, to its file. The chat gets the short version and the path.
