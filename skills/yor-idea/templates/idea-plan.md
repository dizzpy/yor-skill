# Idea <idea-n>: <short title>

**Will branch:** `<branch>` from `<remote>/<base>` (or: current branch `<branch>`, --here) · **Flags:** <flags or none>
**Gates:** Already exists <no / partly: `<file>`> · Story overlap <none / story <id> covers this> · Out of scope <ok / conflicts with …> · Design <n/a / ok / missing> · SRS <not relevant / read FR-xxx> · Migration <none / additive / destructive ⚠>

---

## Part A. The story I propose

### The idea
> <the human's words, exactly>

### What I understood
<3 to 5 plain sentences: who uses it, what they can do, why, and the key rule>

### Acceptance criteria
- **AC1** <testable behaviour>
- **AC2** <testable behaviour> *(my reading)*
- …

### Test cases
| Id | Covers | Action | Expected result |
|---|---|---|---|
| <tc_prefix>001 | AC1 | <what the user does> | <exact behaviour, message, status> |
| <tc_prefix>002 | AC1 (negative) | <wrong input / wrong role / someone else's data> | <refused how> |
| <tc_prefix>003 | AC2 | … | … |

### Out of scope
- <what this idea will not do>

### Later ideas (parked, not built)
- <nice extras you thought of; the human can turn them into new ideas>

### Questions (I will not build until these are answered)
1. **<topic>**: <the problem>. Found: "<quote or file:line>".
   - a) <option> **(recommended)**: <why>
   - b) <option>

_No questions_ if none.

---

## Part B. The plan

### Files
**Create**
- `<path>`: <why>

**Change**
- `<path>`: <what changes>

### Before → After
| Area | Before | After |
|---|---|---|
| <screen / route / action / table / rule> | <today> | <after this idea> |

### Coverage
| AC | Implemented in | Test (test case) |
|---|---|---|
| AC1 | `<file>` | <tc_prefix>001, 002 (unit / e2e in `<spec>`) |

### Risks and security
- <authorization / ownership → how>
- <double submit / race → how>
- <personal data → how>
- <impact on other features: <files/routes> → regression tests to run>

### Commit plan
1. `feat(<area>): …`
2. `test(<area>): …`

### Size
<S / M / L> · <n> files · Build: <single agent / split>
<If L: "This is bigger than an idea. I recommend writing a Dev + QA story first, or splitting it into: …">

**Confirm the story and the plan, or tell me what to change.**
