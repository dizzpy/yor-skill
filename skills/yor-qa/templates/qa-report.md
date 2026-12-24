# QA report: Story <id> <title>

**Developer:** @<handle> · **Tester:** @<handle> · **Build:** `<branch>` @ `<commit>` (PR #<n>) · **Date:** DD / MM / YYYY · **Flags:** <flags or none>

## Summary
✅ <n> passed · ❌ <n> failed · ⛔ <n> blocked · ⏭ <n> not run · 🐞 <n> bugs (C <n> / H <n> / M <n> / L <n>)

## Test cases
| TC | Scenario | Priority | How tested | Result | Evidence | Bug |
|---|---|---|---|---|---|---|
| <TC>-001 | … | High | dev e2e / QA script / browser / manual | ✅ Pass | `<command> -g <TC>-001` | — |
| <TC>-002 | … | High | QA script | ❌ Fail | screenshots/<TC>-002.png | <BUG>-001 |

## Acceptance criteria
| AC | Test cases | Result |
|---|---|---|

## Regression
| Area | Tests run | Result |
|---|---|---|
| <area from impact> | `<command>` | ✅ <n> passed / ❌ |

Scope: <affected areas only / full suite (--full-regression)>

## Security and accessibility
| Probe | Target | Result | Bug |
|---|---|---|---|
| Ownership (IDOR) | `<url/action>` | ✅ / ❌ | |
| Rate limit (codes) | `<flow>` | ✅ / ❌ / ⏭ n/a | |
| axe | <screens> | ✅ 0 serious / ❌ <n> | |

## NFRs
| Requirement | Check | Result |
|---|---|---|

## Layout and language
| Screen | <viewport 1> L | <viewport 1> D | <viewport 2> L | <viewport 2> D | <locales…> |
|---|---|---|---|---|---|

## Code review findings (not tied to one test case)
| Severity | File:line | Finding |
|---|---|---|

## Flaky this run
| Test | First run | Re-run | Note |
|---|---|---|---|

## Commands run
| Command | Result |
|---|---|
| `<lint>` | |
| `<typecheck>` | |
| `<unit …>` | |
| `<e2e …>` | |
| `npx playwright test -c <qa_scratch>/playwright.qa.config.ts …` | |

## Exit criteria (ticked only when a step in this run proves it)
- [ ] All planned test cases executed
- [ ] All Must and High test cases pass
- [ ] No Critical or High defects open
- [ ] Medium/Low defects documented with a resolution plan
- [ ] All acceptance criteria verified
- [ ] Evidence attached
- [ ] Regression of affected areas passes

**Verdict:** Ready to merge / Ready with follow-ups (<bug ids>) / Not ready (<bug ids or regression area>)

---
<!-- Everything above goes in qa-report-<id>.md. Everything below is the Chat message: send it, do not save it. -->

# Chat message

**QA: Story <id> <title>** · build `<branch>` @ `<commit>`
**Verdict: <Ready to merge / Ready with follow-ups / Not ready>**: <one line why, including regression>

✅ <n> passed · ❌ <n> failed · ⛔ <n> blocked · ⏭ <n> not run

**Bugs**
| Id | Severity | What is wrong | Where |
|---|---|---|---|
| <BUG id> | <severity> | <one line> | `<file:line>` |

**Not proven:** <every test case or check that is blocked, not run or flaky, with the reason; or "nothing">
**For you to test by hand:** <up to 3 checks: what to do, what to look for; more than 3: "<n> checks in `<path>/manual-test-guide.md`"; or "nothing">

Report: `<path>/qa-report-<id>.md` · Bugs: `<path>/bugs-<id>.md`
