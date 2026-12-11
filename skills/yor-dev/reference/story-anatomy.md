# Story anatomy: what each section tells you

A story is usually a pair: a **Dev story** and a **QA story** (paths in the profile's `docs`). Section names vary between teams; map yours to these roles. If a story has no QA story, the Dev story's acceptance criteria are the whole contract. Say so in the plan.

## Dev story

| Section (typical name) | What to take from it |
|---|---|
| Traceability | The requirement ids to look up in the SRS, and **only** these |
| Story information | Area = which folders you will touch; screen codes to find in the design and screens doc |
| Screens and components | Design links (desktop + mobile), what to build vs only reference, **existing components to reuse** |
| Story / scope | What is in. Anything not listed is out |
| Acceptance criteria (AC) | The contract. Each AC maps to code and to at least one test |
| Tasks | A suggested breakdown. File names are hints, not orders |
| Dependencies | Stories that must be done first. **The status column can be stale: check the code is really on the base branch** |
| Dev notes | Team decisions and gotchas. They beat the design and the SRS |
| Architecture / compliance | The project rules that matter most for this story |
| Testing requirements | Which test case goes in which test layer, and the e2e spec file name |
| Out of scope | Never build these. A request for them is a question for the human |

## QA story

| Section | What to take from it |
|---|---|
| Screens under test | The frames the tester compares, at each viewport |
| Test scope | In-scope negative and security cases, which you must handle in code |
| Test scenarios | Each test case: preconditions = test data; Expected result = exact behaviour (status, message, error code) |
| AC coverage | The AC ↔ test case map; use it for your coverage table |
| Test data | What the seed or fixtures must provide |
| Environment / automation | Spec file names and run setup |

## Precedence

Use the profile's `story.precedence` (default **story decisions > design > SRS**). If two sources disagree and the Dev notes do not settle it, it is a **question for the human**, not a choice for you.

## No formal story?

Only an idea, no story file at all ("add a CSV export")? Use `/yor-idea "<idea>"`. It writes the story with you and saves it as `reports/idea-<n>/story.md`.

A story file that is only a short task description, with no ACs or test cases:
- Treat the description as the scope, and write acceptance criteria yourself **in the plan** as a question: "I read the done criteria as: … Correct?"
- Write test cases with ids `<tc_prefix>001…` in the plan so tests can be named after them.
