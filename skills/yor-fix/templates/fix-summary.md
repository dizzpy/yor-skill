# Fixed: Story <id> — <n> bug(s)

**Branch:** `<branch>` · **Flags:** <flags or none> · **Bug file:** `<reports path>/bugs-<id>.md`

## <BUG id> — <summary>
- **Cause:** `<file:line>` <one line>
- **Change:** <one line per file>
- **Test:** `<file>` "<test name>": failed before, passes now

## Results (run by me)
| Check | Command | Result |
|---|---|---|
| Bug tests | `<cmd>` | ✅ <n> passed |
| QA test cases | `<cmd>` | ✅ / ⏭ |
| Lint / types | `<cmds>` | ✅ |
| Unit (touched) | `<cmd>` | ✅ |
| Regression | `<cmds>` | ✅ |
| Security probe | `<cmd>` | ✅ / ⏭ n/a |

## Not fixed
- <BUG id>: <could not reproduce / waiting for an answer / out of scope> — <what I tried>

## Follow-ups
- <same pattern elsewhere the human chose to defer>

## Handover (run these yourself; Yor does not commit or push)
```bash
git add <files for bug 1>
git commit -m "fix(<area>): <what> (<BUG id>)"

git add <files for bug 2>
git commit -m "fix(<area>): <what> (<BUG id>)"

git push
```
Then run `/yor-qa <story> --retest`.
