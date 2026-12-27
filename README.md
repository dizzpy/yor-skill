<div align="center">

# 🧭 yor-skill

**Skills that make AI coding agents work like careful engineers.**

From a story, an idea or a bug: it plans, you approve, it builds and proves it with tests, and the commits stay yours.

[![Version](https://img.shields.io/badge/version-0.3.0-blue)](CHANGELOG.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-5-orange)](#-the-skills)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-supported-8A2BE2)](#-install)
[![OpenCode](https://img.shields.io/badge/OpenCode-supported-555)](#-install)

[Quick start](#-quick-start) •
[The skills](#-the-skills) •
[Install](#-install) •
[Rules](#-the-rules) •
[Project profile](#-project-profile) •
[Changelog](CHANGELOG.md)

</div>

---

```text
/yor-dev 2.5        read story   → questions → plan → ✋ approve → build → verify → hand over
/yor-idea "…"       your idea    → mini story + plan → ✋ approve → build → verify → hand over
/yor-qa 2.5         read story   → test plan → ✋ approve → test everything → report + bugs
/yor-fix 2.5        reproduce    → fix plan  → ✋ approve → fix → prove → hand over
/yor-explain "…"    find code    → trace the flow → explain with file:line   (read only)
```

Works with any agent that supports `SKILL.md` skills, including **Claude Code** and **OpenCode**.

---

## ⚡ Quick start

```bash
# 1. Install all five skills (macOS, Linux; for Windows see Install)
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash

# 2. Open a project in your agent and try it (no code is written with --plan-only)
/yor-dev 2.5 --plan-only
/yor-idea "let admins export the bookings list as CSV" --plan-only
```

The first run sets up a profile for the project with you. Full steps, including the safety guards, are in [Install](#-install).

---

## 💡 Why yor-skill

Most agents read a prompt, write code, and say "done". You don't know what they built, why, or whether it really works.

yor-skill turns the agent into a careful engineer that follows a real development cycle:

| | |
|---|---|
| 📖 **Understands before it builds** | Reads the Dev story, QA story, requirements and existing code, then asks about anything unclear. |
| 💭 **No story? No problem** | Give it an idea in plain words and it writes a small story with you first. |
| ✋ **You approve every plan** | No code is written until you confirm. No guessing, no surprise features. |
| ✅ **Proves its work** | Lint, types, unit, e2e, regression, security and accessibility checks. A check counts as passed only if it actually ran and passed. |
| 🔒 **Git stays yours** | It creates the feature branch, but never commits, pushes, merges or rebases. You get ready-to-paste commands. |
| 🪙 **Careful with tokens** | Loads instructions only when a phase needs them, keeps full logs in files, and writes each report once. The chat gets the short version. |
| 🧹 **Your repo stays clean** | Plans, reports and memory live in `~/.yor`, not in your project. |
| 🔁 **One set of skills, any project** | Everything project-specific lives in one profile file. |

---

## 🧰 The skills

| Skill | Use it when | Changes code? | Approval stop |
|---|---|---|---|
| [`/yor-dev`](#yor-dev--build-a-story) `<story>` | You have a Dev + QA story to build | Yes, on a new branch | Before any code |
| [`/yor-idea`](#yor-idea--build-a-small-feature-with-no-story) `"<idea>"` | You have an idea for a small feature but no story | Yes, on a new branch | Before the branch and any code |
| [`/yor-qa`](#yor-qa--test-a-story) `<story \| idea \| PR \| branch>` | Someone built a story and it needs testing | No (QA scripts only, in `.yor-qa/`) | Before running tests |
| [`/yor-fix`](#yor-fix--fix-reported-bugs) `<bug \| story \| idea>` | QA reported bugs | Yes, the smallest fix | Before the fix |
| [`/yor-explain`](#yor-explain--understand-the-code) `"<area>"` | You want to understand code, or check if an idea fits | No, read only | None needed |

### How they fit together

```mermaid
flowchart LR
    E["🔍 /yor-explain<br/>does it fit?"] -.-> I
    S[("📄 Dev + QA story")] --> D["🛠 /yor-dev"]
    I["💭 /yor-idea"] --> B
    D --> B{{"✋ you approve<br/>& commit"}}
    B --> Q["🧪 /yor-qa"]
    Q -- bugs --> F["🩹 /yor-fix"]
    F --> R["🧪 /yor-qa --retest"]
    Q -- clean --> M(["✅ ready to merge"])
    R --> M
```

### A typical session

```text
/yor-explain checkout --feasibility "add a discount code"   # does it fit? how big?
/yor-idea "add a discount code field to checkout"           # mini story → approve → build
# you commit and push
/yor-qa idea-1                                              # test it
/yor-fix idea-1 --all-open                                  # fix what QA found
/yor-qa idea-1 --retest                                     # confirm the fixes
```

---

### `/yor-dev` · build a story

Reads the Dev story, QA story, requirements and existing code, asks about anything unclear, shows a short plan with a link to the full one, and **stops for your approval**. Then it builds, runs every check, and gives you a short summary with ready-to-paste commit commands.

```text
/yor-dev 2.5
```

> [!TIP]
> Typing `/yor-dev` followed by a sentence instead of a story id hands over to `/yor-idea`.

<details>
<summary><b>Phases</b></summary>

| # | Phase | What happens |
|---|---|---|
| 1 | Setup | Finds the story files, checks for uncommitted changes, creates `feat/story-<id>-<slug>` from the base branch |
| 2 | Read | Dev story, QA story, requirements, design, existing code, past decisions; checks dependencies, conflicts, impact and migration risk |
| 3 | **Plan ✋** | Understanding, questions, files, before → after, coverage, risks, commit plan. **Stops for your approval** |
| 4 | Build | Data → domain → routes → UI → text → tests. Larger stories split across parallel builders after the foundation |
| 5 | Verify | Lint, types, unit, story e2e, regression, dependency audit, secret scan, accessibility, query and migration checks, fresh review |
| 6 | Ready for QA | Self-reviews the diff, updates docs, checks the branch against the base, writes the QA handoff and PR description |
| 7 | Summary | What was built, files, coverage, real test results, how to check it |
| 8 | Handover | Ready-to-paste commit and push commands. **You run them** |
| 9 | Memory | Saves decisions and lessons for future stories |

</details>

<details>
<summary><b>Flags</b></summary>

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch (default from the profile, else `development`) |
| `--branch <name>` | Use your own branch name |
| `--plan-only` | Stop after the plan |
| `--quick` | Small stories: short plan, no helper agents, no separate review. Yor suggests it when a story is small |
| `--skip-e2e` | Don't run e2e (reported as *Not run*, never as passed) |

</details>

---

### `/yor-idea` · build a small feature with no story

For when there is no story, just an idea. It finds where the idea fits in the code, writes a mini story with you (acceptance criteria, test case ids, out of scope, questions), shows it with the plan and **stops for your approval**. The branch is created only after you approve; then it builds and verifies exactly like `/yor-dev`.

```text
/yor-idea "let admins export the bookings list as CSV"
```

- **Too vague?** It asks a few questions before planning.
- **Too big?** If the plan comes out large (size L, or a destructive migration), it suggests writing a proper story or splitting the idea. You decide.
- **Ids:** each idea gets an id (`idea-1`, `idea-2` …). Its approved story is saved as `~/.yor/projects/<slug>/reports/idea-<n>/story.md`, so testing and fixing work the same as for stories:

```text
/yor-qa idea-1
/yor-fix idea-1 --all-open
```

<details>
<summary><b>Phases</b></summary>

| # | Phase | What happens |
|---|---|---|
| 1 | Capture | Takes your words as they are, checks for uncommitted changes, flags it early if the idea sounds too big |
| 2 | Explore | Finds where the idea fits, patterns to copy, whether it already exists, and whether a story or Out of Scope already covers it |
| 3 | **Story + plan ✋** | Mini story (acceptance criteria, test case ids, out of scope, questions) plus the usual plan. **Stops for your approval** |
| 4 | Branch + build | Creates `feat/<slug>` only after you approve, then builds like `/yor-dev` |
| 5–9 | Verify → memory | Same as `/yor-dev` |

</details>

<details>
<summary><b>Flags</b></summary>

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch (default from the profile, else `development`) |
| `--branch <name>` | Use your own branch name (default `feat/<slug>`) |
| `--here` | Build on the current feature branch instead of creating a new one |
| `--plan-only` | Stop after the mini story and plan |
| `--quick` | Short plan, no helper agents, no separate review |
| `--skip-e2e` | Don't run e2e (reported as *Not run*) |

</details>

---

### `/yor-qa` · test a story

Reads the stories, the dev's handoff and the change, shows a test plan **for your approval**, then runs every test case, regression, security probes (ownership, roles, double submit, rate limits, session expiry, script injection) and accessibility checks. It ends with a QA report, a bug file in a paste-ready format, a manual test guide and a clear verdict. It never fixes the developer's code.

```text
/yor-qa 2.5
/yor-qa idea-1
/yor-qa 142            # a PR number
```

**Verdict:** 🟢 Ready to merge · 🟡 Ready with follow-ups · 🔴 Not ready

<details>
<summary><b>Flags</b></summary>

| Flag | Effect |
|---|---|
| `--retest` | Re-test only fixed bugs, plus related regression |
| `--only TC-2.5-003,TC-2.5-007` | Run only these test cases |
| `--full-regression` | Run the whole suite, not just affected areas |
| `--no-visual` | Skip screenshot and layout checks |

</details>

---

### `/yor-fix` · fix reported bugs

Reproduces each bug with a failing test first, shows a fix plan **for your approval**, makes the smallest correct fix, proves the test now passes, runs regression, and marks the bug *Fixed (awaiting commit)*. One commit command per bug. Only QA marks a bug *Verified*.

```text
/yor-fix BUG-2.5-003
/yor-fix 2.5 --all-open
```

<details>
<summary><b>Flags</b></summary>

| Flag | Effect |
|---|---|
| `--all-open` | Every open bug for the story or idea, one approval each |
| `--severity critical,high` | Only these severities |
| `--plan-only` | Diagnose and plan, no changes |

</details>

---

### `/yor-explain` · understand the code

Read only. Explains how an area of the codebase works, pointing at a `file:line` for every step: where it starts, how the flow goes, the rules it enforces, the data it touches, side effects, tests and gotchas. No branch, no changes, no tests run, so no approval stop.

```text
/yor-explain "how does booking cancellation work"
/yor-explain modules/payments --deep --diagram
/yor-explain checkout --feasibility "add a discount code field"
```

If it spots something that looks like a bug, it tells you with `file:line` and suggests the next command. It never fixes anything.

<details>
<summary><b>Flags</b></summary>

| Flag | Effect |
|---|---|
| `--deep` | Full end-to-end trace, including error paths, tests and git history for non-obvious code |
| `--feasibility "<idea>"` | "Can we add this, and how big is it?": where it would go, what it touches, risks, size S/M/L, and the next command |
| `--diagram` | Add a Mermaid diagram of the flow |
| `--save` | Save the answer to `~/.yor/projects/<slug>/notes/` for later |

</details>

> [!NOTE]
> No flag can turn off a rule or skip an approval.

---

## 📦 Install

**Requirements:** macOS, Linux or Windows, `git` 2.30 or newer (on Windows, [Git for Windows](https://git-scm.com/download/win), which includes Git Bash), and an agent that supports skills (Claude Code, OpenCode, or another `SKILL.md`-compatible agent).

### Step 1 · Install the skills

Run **one** command for your agent.

| Agent | Command |
|---|---|
| **Claude Code** (and OpenCode) | `curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh \| bash` |
| **OpenCode only**, in its own folder | `curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh \| bash -s -- --target opencode` |
| **Windows** (PowerShell), Claude Code and OpenCode | `irm https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.ps1 \| iex` |
| **Any other agent** (Cursor, Codex, Gemini CLI …), needs Node.js | `npx skills add dizzpy/yor-skill -g` |

The default install goes to `~/.claude/skills/`, which OpenCode also reads, so one install covers both. With `npx skills`, `-g` makes the skills available in every project.

> [!IMPORTANT]
> Always install all five skills together. They share the rules and setup inside `yor-dev`.

### Step 2 · Check it worked

```bash
ls ~/.claude/skills
# yor-dev  yor-explain  yor-fix  yor-idea  yor-qa
```

Restart your agent, then:

- **Claude Code:** type `/yor`. You should see `/yor-dev`, `/yor-idea`, `/yor-qa`, `/yor-fix` and `/yor-explain`.
- **OpenCode:** type `/yor-dev`. If your version does not list skills as commands, just ask: *"use the yor-dev skill for story 2.5"*.

### Step 3 · Add the safety guards (recommended, 1 minute)

The skills already follow [`rules.md`](skills/yor-dev/reference/rules.md). The guards make your agent **block** dangerous commands (`git commit`, `git push`, `gh pr merge`, `rm -rf`, database resets …) even if the model forgets the rules. The installer saved them in `~/.yor/guards/`.

<details>
<summary><b>Claude Code</b></summary>

If you have no settings file yet:

```bash
cp ~/.yor/guards/claude-code.settings.json ~/.claude/settings.json
```

If you already have `~/.claude/settings.json`, open both files and copy the `deny` and `ask` lists from the guard file into the `permissions` section of yours.

</details>

<details>
<summary><b>OpenCode</b></summary>

If you have no config file yet:

```bash
mkdir -p ~/.config/opencode
cp ~/.yor/guards/opencode.permissions.json ~/.config/opencode/opencode.json
```

If you already have `~/.config/opencode/opencode.json`, copy the `permission` block from the guard file into yours.

</details>

**Test it:** ask your agent to run `git commit -m test`. It should be refused.

<details>
<summary><b>Optional: shorten long test output</b> (Claude Code, needs Node.js)</summary>

The skills already keep test output short. This hook also does it for every other session: when a test, lint or build command **passes** with 60 lines or more, Claude sees only the notable lines (warnings, skips) and the last 20. Failed commands are never shortened.

Copy the `hooks` section of `~/.yor/guards/claude-code.output-filter.json` into `~/.claude/settings.json`. If you already have a `PostToolUse` list, add the entry to it.

</details>

### Step 4 · Use it in a project

```bash
cd ~/work/my-project
```

Then, in your agent, build a story or start from an idea:

```text
/yor-dev 2.5 --plan-only
/yor-idea "let admins export the bookings list as CSV" --plan-only
```

The first time, yor-skill sets up the project with you: it looks at your repo (scripts, docs, branches, tests), proposes a profile, and asks you to confirm. Then it shows you the plan, without writing any code. When the plan looks right, run the same command again without `--plan-only`.

### Install options

| Option | Does |
|---|---|
| `--target claude` | Install to `~/.claude/skills` (default) |
| `--target opencode` | Install to `~/.config/opencode/skills` |
| `--target agents` | Install to `~/.agents/skills` |
| `--ref v0.2.0` | Install a specific version |
| `--link` | Symlink instead of copy (from a clone only) |
| `--uninstall` | Remove the skills (keeps your data in `~/.yor`) |

Add options after `bash -s --`, for example: `curl … | bash -s -- --ref v0.2.0`

On Windows the options are `-Target`, `-Ref`, `-Link` and `-Uninstall`:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.ps1))) -Target opencode
```

<details>
<summary><b>Want to edit the skills?</b> Clone and link instead</summary>

Your edits apply right away:

```bash
git clone https://github.com/dizzpy/yor-skill.git
cd yor-skill
./install.sh --link       # Windows: .\install.ps1 -Link
./scripts/check.sh        # checks links, front matter and sizes
```

</details>

### Update and uninstall

```bash
# update: run the install again
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash

# uninstall (keeps ~/.yor)
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash -s -- --uninstall
```

---

## 🛡 The rules

Always on, for every skill. A project can add rules but never remove them.

| Area | Rule |
|---|---|
| **Git** | Fetch, branch and switch only. Never commit, push, merge, rebase, reset or stash. Never merges or closes a PR. |
| **Destructive actions** | No deleting folders, resetting databases or editing merged migrations. |
| **Services** | Never starts or stops your dev server or Docker. It asks you. |
| **Secrets & personal data** | Never printed, logged or stored in reports. |
| **Packages** | No new packages without asking. |
| **Scope** | Builds only the approved plan. A new question means it stops and asks. |
| **Truth** | Never claims a pass it didn't see. Never weakens or skips a test. |

Full text: [`rules.md`](skills/yor-dev/reference/rules.md)

---

## 🔧 Project profile

Each project gets one profile at `~/.yor/projects/<slug>/project.yaml`, outside your repo. It tells the skills where your docs are, which commands to run, how to log in for tests, and any project rules. **You don't write it by hand:** the first run builds it with you.

<details>
<summary><b>Example profile</b></summary>

```yaml
slug: my-app
path: /Users/you/work/my-app

git:
  base_branch: development
  branch_pattern: "feat/story-{id}-{slug}"

docs:
  dev_story: "docs/stories/*/story-{id}-*.md"
  qa_story: "docs/qa-stories/*/qa-{id}-*.md"

idea:
  branch_pattern: "feat/{slug}"
  tc_prefix: "TC-{id}-"          # TC-idea-1-001

commands:
  dev_server: "npm run dev"
  lint: "npm run lint"
  typecheck: "npm run typecheck"
  unit: "npm test -- {paths}"
  e2e: "npx playwright test {spec} -g \"{grep}\""

extra_rules:
  - "Payment features are out of scope."
```

Every option is in [`project.example.yaml`](skills/yor-dev/reference/project.example.yaml).

</details>

### Where files go

```text
~/.yor/
├── guards/                     safety configs to merge into your agent
└── projects/<slug>/
    ├── project.yaml            the project profile
    ├── reports/story-<id>/     plan, summary, QA handoff, PR description,
    │                           QA report, bugs, manual test guide, fix plans
    ├── reports/idea-<n>/       the same, plus story.md (the approved idea)
    ├── notes/                  saved /yor-explain answers (--save)
    ├── state/                  progress, so a stopped run can continue
    ├── logs/                   full output of the last run of each check
    └── memory/                 decisions, lessons, progress, flaky tests
```

The only folder yor-skill creates inside your repo is `.yor-qa/`, for QA test scripts that must run with your test setup. It is added to `.git/info/exclude`, so git never sees it.

---

## 📝 Writing stories for yor-skill

yor-skill works best with a **Dev story** and a **QA story** per feature:

| Story | Contains |
|---|---|
| **Dev story** | Scope, acceptance criteria (AC1, AC2 …), screens, dependencies, dev notes, out of scope |
| **QA story** | Test cases with ids (`TC-2.5-001` …), expected results, test data |

See [`story-anatomy.md`](skills/yor-dev/reference/story-anatomy.md) for what each section does.

Worked examples of what Yor writes: [a plan and summary](skills/yor-dev/examples/sample-plan-and-summary.md), [an idea](skills/yor-idea/examples/sample-idea.md), [a bug file](skills/yor-qa/examples/sample-bugs.md).

- **Only a short task description?** That works too: yor-skill writes the acceptance criteria and test case ids into the plan for you to confirm.
- **No story at all, just an idea?** Use `/yor-idea "<idea>"`.

---

## 📂 Repository layout

```text
yor-skill/
├── skills/
│   ├── yor-dev/        build a story (also holds the shared rules, setup and profile template)
│   ├── yor-idea/       build a small feature from an idea
│   ├── yor-qa/         test a story or idea
│   ├── yor-fix/        fix reported bugs
│   └── yor-explain/    explain code, check feasibility (read only)
├── guards/             permission guards for Claude Code and OpenCode, optional output filter
├── scripts/check.sh    checks links, front matter and sizes before a release
├── install.sh          installer for macOS / Linux (curl, clone or link)
├── install.ps1         installer for Windows
└── CHANGELOG.md
```

---

<div align="center">

**[MIT](LICENSE) © dizzpy**

</div>
