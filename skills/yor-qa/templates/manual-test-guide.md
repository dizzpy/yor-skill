# Manual test guide: Story <id>

## Setup
```bash
git switch <branch> && git pull          # you run this; Yor does not pull
<commands.dev_server>
# if there are new migrations or seed changes, run the project's migrate and seed commands
```
Open <commands.app_url>

## Logins
| Role | How (from the project profile; never real passwords here) |
|---|---|
| <role> | <testing.logins.role> |

## Test data to create
- <what, and how: UI steps or helper>

## Checks
### <TC id or screen code>: <name>
**URL:** `<url>` · **Login:** <role>
1. …
2. …
**Look for:** <expected, quoted from the QA row>
**Result:** ☐ Pass ☐ Fail → if Fail, note the bug id

### Visual: <screen> vs design
Desktop <design link> · Mobile <design link>
- [ ] Each viewport, light / dark: matches the design (spacing, text, components)
- [ ] Smallest viewport: no horizontal scroll, ~44px tap targets, full-width buttons where designed
- [ ] Every locale: no clipped letters, no raw keys, text wraps
- [ ] Keyboard only: sensible tab order, visible focus, Enter submits
- [ ] Screen reader: labels and errors are announced
- [ ] Out-of-scope parts are not shown

## Record results
Update the Result column in `<reports path>/qa-report-<id>.md` and add any new bug to `bugs-<id>.md`.
