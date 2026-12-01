# QA handoff: Story <id> <title>

**From:** @<dev> · **To:** @<qa> · **Branch:** `<branch>` @ `<sha after the human commits>` · **Base:** `<remote>/<base>`

## What changed (for testers)
- <user-visible change, one line each>

## Where to look
| Screen / route | Roles | Notes |
|---|---|---|
| `<url>` | <roles> | <what is new here> |

## Test data I created or need
- <seed change / helper / how to create the data>

## Checks I ran
| Check | Result |
|---|---|
| Story e2e | ✅ <n> passed / ⏭ Not run (skipped by flag): **QA please run** |
| Regression | ✅ <areas> |
| Accessibility | ✅ / ⏭ |

## Defaults I built for open questions
- <question> → built <default> (`TODO(#issue)`). **Not a bug** unless the team decides otherwise.

## Known limits
- <anything not done, out of scope, or behaving by design>

## Areas at risk (please regression-test)
- <feature/route that shares code with this change>
