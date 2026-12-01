# Plan: Story <id> <title>

**Branch:** `<branch>` from `<remote>/<base>` @ `<sha>` · **Dev:** @<handle> · **QA:** @<handle> · **Flags:** <flags or none>
**Gates:** Dependencies <ok / 2.3 not on base> · Design <ok / frame missing / not configured> · SRS <read FR-xxx / not available> · Migration <none / additive / destructive ⚠>

## 1. What I understood
<3 to 5 plain sentences: who, what, why, and the key rule>

## 2. Questions (I will not build until these are answered)
1. **<topic>**: <the problem>. Story says "…" (§AC3); design shows "…" (<screen> desktop).
   - a) <option> **(recommended)**: <why>
   - b) <option>
2. …

_No questions_ if none.

## 3. Files
**Create**
- `<path>`: <why>

**Change**
- `<path>`: <what changes>

## 4. Before → After
| Area | Before | After |
|---|---|---|
| Route `<path>` | does not exist | <screen> with … |
| Action `<name>` | — | <state change> in a transaction, audit row |
| DB | <what is missing> | <table/column/index/sequence> + migration `<name>` |
| Rule | — | <rule> (<requirement id>) |

## 5. Coverage
| AC | Implemented in | Test (test case) |
|---|---|---|
| AC1 | `<file>` | <TC id> (unit / e2e) |

## 6. Risks and security
- <authorization / ownership → how>
- <double submit / race → how>
- <personal data → how>
- <migration risk → safe path>
- <impact on other features: <files/routes> → regression tests to run>

## 7. Commit plan
1. `feat(db): …`
2. `feat(<domain>): …`
3. `feat(<area>): …`
4. `feat(i18n): …`
5. `test(<domain>): …`

## 8. Size
<S / M / L> · <n> files · Build: <single agent / split: foundation by lead, then UI · text · tests>

**Confirm the plan, or tell me what to change.**
