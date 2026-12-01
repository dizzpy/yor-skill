# Fix plan: <BUG id> — <one-line summary>

**Story:** <id> · **Severity:** <severity> · **Branch:** `<branch>` @ `<sha>` · **Flags:** <flags or none>

## Bug
<one line in plain words, and the AC / test case it breaks>

## Reproduced
- Test: `<file>` "<TC id> <BUG id> <description>"
- Failure (real output):
  ```
  <the failing assertion / error>
  ```

## Cause
`<file:line>`: <what is wrong and why>

## Change
| File | What changes |
|---|---|
| `<path>` | <change> |
| `<test path>` | new test for the bug (stays in the suite) |

## Same mistake elsewhere
- `<file:line>`: <same pattern> → a) fix now in this change **(recommended if small)**, b) list as a follow-up
- _None found_

## Risk and regression
- <what else uses this code>
- Will run: <tests>

**Confirm the fix, or tell me what to change.**
