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
| Secret scan | `<cmd>` | ✅ / ❌ / ⏭ not configured |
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

## Pre-commit checklist
- [ ] All checks in the table above pass (or are explained)
- [ ] Every test case has a test with its id in the name
- [ ] New text keys in every locale; no hardcoded text
- [ ] No debug logs, untyped escape hatches, or personal data in logs
- [ ] Server authorization + ownership in every new action and page
- [ ] Audit rows where the story needs them
- [ ] New migration only (no merged migration edited); env example updated if env changed
- [ ] Nothing outside the story's scope
- [ ] Checked at every viewport, theme and locale
- [ ] `git diff --stat <remote>/<base>...` shows only planned files

## Open questions / TODOs left
- `TODO(#<issue>)`: <default built>

## Handover (run these yourself; Yor does not commit or push)
QA handoff: `<reports path>/qa-handoff.md` · PR description: `<reports path>/pr-description.md`

```bash
git add <migration files>
git commit -m "feat(db): <what> <scope suffix>"

git add <domain folder>
git commit -m "feat(<domain>): <what> <scope suffix>"

git add <route/ui files>
git commit -m "feat(<area>): build <screens> <scope suffix>"

git add <message files>
git commit -m "feat(i18n): add <locales> messages for <screens> <scope suffix>"

git add <test files>
git commit -m "test(<domain>): cover <TC first> to <TC last> <scope suffix>"

git push -u <remote> <branch>
```
