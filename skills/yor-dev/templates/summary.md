# Done: Story <id> <title>

**Branch:** `<branch>` from `<remote>/<base>` · **Flags:** <flags or none> · **Plan:** `<reports path>/plan.md`

## What I built
- <plain words, one bullet per feature>

## Files
**Created**
- `<path>`: <one line>

**Changed**
- `<path>`: <one line>

## Coverage
| AC | Where | Test case | Test |
|---|---|---|---|
| AC1 | `<file>` | <TC id> | `<spec>` "<TC id> …" |

## Test results (run by me)
| Check | Command | Result |
|---|---|---|
| Lint | `<cmd>` | ✅ pass / ❌ <error> |
| Types | `<cmd>` | ✅ / ❌ |
| Unit | `<cmd>` | ✅ 12 passed / ❌ 1 failed: <name> |
| Story e2e | `<cmd>` | ✅ 7 passed / ⏭ Not run (skipped by flag) |
| Regression | `<cmds>` | ✅ / ❌ |
| Dependency audit | `<cmd>` | ✅ / ⚠ <n> high (explained below) / ⏭ not configured |
| Secret scan | `<cmd>` | ✅ / ❌ / ⏭ not configured / ⏭ command scans commits only |
| Accessibility | axe on <screens> | ✅ / ❌ <n> serious / ⏭ |
| Migration | `<cmd>` | ✅ new migration only / ⏭ no DB change |
| Fresh review | reviewer agent | <n> findings fixed, <n> listed below / ⏭ --quick |

## How to check it
Start: `<dev_server>` → <app_url>

| # | Page (URL) | Login | Try this | You should see |
|---|---|---|---|---|
| 1 | `<url>` | <role> | <action> | <result> |

Also check each page at <viewports>, <themes>, and in <locales>.

## Docs and migration notes
- Docs updated: <files, or "none needed">
- Migration: <name>, <additive / destructive + safe path>, rollback: <how>

## Review findings not fixed
| Severity | File:line | Finding | Why left |
|---|---|---|---|

## Pre-commit checklist (tick what you checked)
- [ ] All checks in the table above pass (or are explained), and every test case has a test with its id in the name
- [ ] New text keys in every locale; no hardcoded text, debug logs or personal data in logs
- [ ] Server authorization + ownership in every new action and page; audit rows where the story needs them
- [ ] New migration only (no merged migration edited); env example updated if env changed
- [ ] Only planned files changed (the diff command in verify-checks.md), nothing outside the story's scope

## Open questions / TODOs left
- `TODO(#<issue>)`: <default built>

---
<!-- Everything above goes in summary.md. Everything below is the Chat message: send it, do not save it. -->

# Chat message

**Done: Story <id> <title>** on `<branch>`

**What I built:** <one short bullet per feature>

**Checks:** ✅ <passed checks with counts, on one line>
<one line for every check that is ❌ failed, ⛔ blocked or ⏭ not run, with the reason; never leave one out>

**Try it:** `<dev_server>` → <app_url>
<the 1 to 3 checks that matter most: page, login, what to do, what you should see>

**Needs your attention:** <findings not fixed, open questions, destructive migration steps; or "nothing">

**Commit and push (run these yourself; Yor does not commit or push)**
```bash
git add <files>
git commit -m "feat(<area>): <what> <scope suffix>"
# one block per concern: migration, domain, UI, text, tests, docs

git push -u <remote> <branch>
```
<only if the branch is behind the base: "After committing, sync with `git merge <remote>/<base>`, then re-run lint, typecheck and the story's tests.">

Full summary: `<path>/summary.md` · QA handoff: `<path>/qa-handoff.md` · PR description: `<path>/pr-description.md`
