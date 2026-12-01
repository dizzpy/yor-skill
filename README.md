# yor-skill

**Story-driven development skills for AI coding agents.**
Plan first. You approve. It builds, proves it with tests, and hands the commits back to you.

```
/yor-dev 2.5      →  read story → questions → plan → ✋ you approve → build → verify → hand over
/yor-qa 2.5       →  read story → test plan → ✋ you approve → test everything → report + bugs
/yor-fix 2.5      →  reproduce bug → fix plan → ✋ you approve → fix → prove → hand over
```

Works with any agent that supports `SKILL.md` skills, including **Claude Code** and **OpenCode**.

---

## Why yor-skill

Most agents read a prompt, write code, and say "done". You don't know what they built, why, or whether it really works.

yor-skill turns the agent into a careful engineer that follows a real development cycle:

- **Understands before it builds.** It reads the Dev story, the QA story, the relevant requirements and the existing code, then asks you about anything unclear.
- **You approve every plan.** No code is written until you confirm. No guessing, no surprise features.
- **Proves its work.** Lint, types, unit, e2e, regression, security and accessibility checks. A check counts as passed only if it actually ran and passed.
- **Git stays yours.** It creates the feature branch, but never commits, pushes, merges or rebases. You get ready-to-paste commands.
- **Your repo stays clean.** Plans, reports and memory live in `~/.yor`, not in your project.
- **One set of skills, any project.** Everything project-specific lives in one profile file.

---

## Install

You need **macOS or Linux**, `git`, and an agent that supports skills (Claude Code, OpenCode, or another `SKILL.md`-compatible agent).

### Step 1: Install the skills

Pick your agent and run **one** command in your terminal.

**Claude Code**

```bash
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash
```

Installs to `~/.claude/skills/`.

**OpenCode**

```bash
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash
```

Same command: OpenCode also reads skills from `~/.claude/skills/`. If you only use OpenCode and want them in its own folder:

```bash
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash -s -- --target opencode
```

**Both Claude Code and OpenCode**

Use the first command. One install works for both.

**Any other agent** (Cursor, Codex, Gemini CLI …), using the skills CLI (needs Node.js):

```bash
npx skills add dizzpy/yor-skill -g
```

It asks which agents to install for. `-g` makes the skills available in every project.

> Always install all three skills (`yor-dev`, `yor-qa`, `yor-fix`). `yor-qa` and `yor-fix` use the rules and setup inside `yor-dev`.

### Step 2: Check it worked

```bash
ls ~/.claude/skills
# yor-dev  yor-fix  yor-qa
```

Restart your agent, then:

- **Claude Code:** type `/yor`. You should see `/yor-dev`, `/yor-qa` and `/yor-fix`.
- **OpenCode:** type `/yor-dev`. If your version does not list skills as commands, just ask: *"use the yor-dev skill for story 2.5"*.

### Step 3: Add the safety guards (recommended, 1 minute)

The skills already follow [`rules.md`](skills/yor-dev/reference/rules.md). The guards make your agent **block** dangerous commands (`git commit`, `git push`, `rm -rf`, database resets …) even if the model forgets the rules. The installer saved them in `~/.yor/guards/`.

**Claude Code**

If you have no settings file yet:

```bash
cp ~/.yor/guards/claude-code.settings.json ~/.claude/settings.json
```

If you already have `~/.claude/settings.json`, open both files and copy the `deny` and `ask` lists from the guard file into the `permissions` section of yours.

**OpenCode**

If you have no config file yet:

```bash
mkdir -p ~/.config/opencode
cp ~/.yor/guards/opencode.permissions.json ~/.config/opencode/opencode.json
```

If you already have `~/.config/opencode/opencode.json`, copy the `permission` block from the guard file into yours.

**Test it:** ask your agent to run `git commit -m test`. It should be refused.

### Step 4: Use it in a project

```bash
cd ~/work/my-project
```

Then, in your agent:

```
/yor-dev 2.5 --plan-only
```

The first time, yor-skill sets up the project with you: it looks at your repo (scripts, docs, branches, tests), proposes a profile, and asks you to confirm. Then it reads story 2.5 and shows you the plan, without writing any code.

When the plan looks right, run it for real:

```
/yor-dev 2.5
```

### Install options

| Option | Does |
|---|---|
| `--target claude` | Install to `~/.claude/skills` (default) |
| `--target opencode` | Install to `~/.config/opencode/skills` |
| `--target agents` | Install to `~/.agents/skills` |
| `--ref v0.1.0` | Install a specific version |
| `--uninstall` | Remove the skills (keeps your data in `~/.yor`) |

Add options after `bash -s --`, for example: `curl … | bash -s -- --ref v0.1.0`

**Want to edit the skills?** Clone and link instead, so your edits apply right away:

```bash
git clone https://github.com/dizzpy/yor-skill.git
cd yor-skill
./install.sh --link
```

---

## The skills

### `/yor-dev <story>`: build a story

| # | Phase | What happens |
|---|---|---|
| 1 | Setup | Finds the story files, checks for uncommitted changes, creates `feat/story-<id>-<slug>` from the base branch |
| 2 | Read | Dev story, QA story, requirements, design, existing code, past decisions; checks dependencies, conflicts, impact and migration risk |
| 3 | Plan ✋ | Understanding, questions, files, before → after, coverage, risks, commit plan. **Stops for your approval** |
| 4 | Build | Data → domain → routes → UI → text → tests. Larger stories split across parallel builders after the foundation |
| 5 | Verify | Lint, types, unit, story e2e, regression, dependency audit, secret scan, accessibility, query and migration checks, fresh review |
| 6 | Ready for QA | Checks the branch against the base, self-reviews the diff, updates docs, writes the QA handoff and PR description |
| 7 | Summary | What was built, files, coverage, real test results, how to check it |
| 8 | Handover | Ready-to-paste commit and push commands. **You run them** |
| 9 | Memory | Saves decisions and lessons for future stories |

| Flag | Effect |
|---|---|
| `--from <branch>` | Base branch (default from the profile, else `development`) |
| `--branch <name>` | Use your own branch name |
| `--plan-only` | Stop after the plan |
| `--quick` | Small stories: short plan, no parallel agents, no separate review |
| `--skip-e2e` | Don't run e2e (reported as *Not run*, never as passed) |

### `/yor-qa <story | PR | branch>`: test a story

Reads the stories, the dev's handoff and the change, shows a test plan **for your approval**, then runs every test case, regression, security probes (ownership, roles, double submit, rate limits, session expiry, script injection) and accessibility checks. Ends with a QA report, a bug file in a paste-ready format, a manual test guide and a clear verdict.

| Flag | Effect |
|---|---|
| `--retest` | Re-test only fixed bugs, plus related regression |
| `--only TC-2.5-003,TC-2.5-007` | Run only these test cases |
| `--full-regression` | Run the whole suite, not just affected areas |
| `--no-visual` | Skip screenshot and layout checks |

### `/yor-fix <bug | story>`: fix reported bugs

Reproduces each bug with a failing test first, shows a fix plan **for your approval**, makes the smallest correct fix, proves the test now passes, runs regression, and marks the bug *Fixed*. One commit command per bug.

| Flag | Effect |
|---|---|
| `--all-open` | Every open bug for the story, one approval each |
| `--severity critical,high` | Only these severities |
| `--plan-only` | Diagnose and plan, no changes |

> No flag can turn off a rule or skip an approval.

---

## The rules

Always on, for every skill. A project can add rules but never remove them. In short:

- **Git:** fetch, branch and switch only. Never commit, push, merge, rebase, reset or stash.
- **No destructive actions:** no deleting folders, resetting databases or editing merged migrations.
- **No services:** never starts or stops your dev server or Docker. It asks you.
- **Secrets and personal data:** never printed, logged or stored in reports.
- **No new packages** without asking.
- **Scope:** builds only the approved plan. New question → it stops and asks.
- **Truth:** never claims a pass it didn't see. Never weakens or skips a test.

Full text: [`rules.md`](skills/yor-dev/reference/rules.md)

---

## Project profile

Each project gets one profile at `~/.yor/projects/<slug>/project.yaml`, outside your repo. It tells the skills where your docs are, which commands to run, how to log in for tests, and any project rules:

```yaml
slug: my-app
path: /Users/you/work/my-app

git:
  base_branch: development
  branch_pattern: "feat/story-{id}-{slug}"

docs:
  dev_story: "docs/stories/*/story-{id}-*.md"
  qa_story: "docs/qa-stories/*/qa-{id}-*.md"

commands:
  dev_server: "npm run dev"
  lint: "npm run lint"
  typecheck: "npm run typecheck"
  unit: "npm test -- {paths}"
  e2e: "npx playwright test {spec} -g \"{grep}\""

extra_rules:
  - "Payment features are out of scope."
```

You don't write it by hand: the first run builds it with you. Every option is in [`project.example.yaml`](skills/yor-dev/reference/project.example.yaml).

---

## Where files go

```
~/.yor/
├── guards/                     safety configs to merge into your agent
└── projects/<slug>/
    ├── project.yaml            the project profile
    ├── reports/story-<id>/     plan, summary, QA handoff, PR description,
    │                           QA report, bugs, fix plans
    ├── state/story-<id>.json   progress, so a stopped run can continue
    └── memory/                 decisions, lessons, progress, flaky tests
```

The only folder yor-skill creates inside your repo is `.yor-qa/`, for QA test scripts that must run with your test setup. It is added to `.git/info/exclude`, so git never sees it.

---

## Writing stories for yor-skill

yor-skill works best with a **Dev story** and a **QA story** per feature:

- **Dev story:** scope, acceptance criteria (AC1, AC2 …), screens, dependencies, dev notes, out of scope
- **QA story:** test cases with ids (`TC-2.5-001` …), expected results, test data

See [`story-anatomy.md`](skills/yor-dev/reference/story-anatomy.md) for what each section does.

Only have a short task description? That works too: yor-skill writes the acceptance criteria and test case ids into the plan for you to confirm.

---

## Update and uninstall

```bash
# update: run the install again
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash

# uninstall (keeps ~/.yor)
curl -fsSL https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.sh | bash -s -- --uninstall
```

---

## License

MIT © dizzpy
