# Idea <idea-n>: <short title>

**Status:** Draft / Approved on <YYYY-MM-DD> · **Dev:** @<people.me> · **Source:** idea (no team story)
**Branch:** `<branch>` · **Test case prefix:** `<tc_prefix>` · **Bug prefix:** `<bug_prefix>`

> This file is both the Dev story and the QA story for this idea. `/yor-dev`, `/yor-qa` and `/yor-fix` read it from here.

## The idea
> <the human's words, exactly>

## What I understood
<3 to 5 plain sentences: who uses it, what they can do, why, and the key rule>

## Acceptance criteria
- **AC1** <testable behaviour>
- **AC2** <testable behaviour> *(my reading)*

## Test cases
| Id | Covers | Preconditions / data | Action | Expected result | Layer |
|---|---|---|---|---|---|
| <tc_prefix>001 | AC1 | <role, data> | <what the user does> | <exact behaviour, message, status> | unit / e2e `<spec>` |
| <tc_prefix>002 | AC1 (negative) | <wrong role / someone else's data> | <action> | <refused how> | … |

## Out of scope
- <what this idea will not do>

## Questions
1. **<topic>**: <the problem>. Found: "<quote or file:line>".
   - a) <option> **(recommended)**: <why>
   - b) <option>

## Decisions (filled in when the human answers)
- <question> → <answer the human gave> (<date>)

## Later ideas (parked, not built)
- <nice extras; the human can turn them into new ideas>

---
<!-- Everything above goes in story.md. Everything below is the Chat message: send it, do not save it. -->

# Chat message

**Idea <idea-n>: <short title>** · will branch `<branch>` from `<remote>/<base>` (or: stays on `<branch>`, --here) · Flags: <flags or none>
<only gates that are not ok: already exists in `<file>`, overlaps story <id>, conflicts with an Out of Scope, destructive migration>

**What I understood:** <2 to 3 sentences, with the key rule>

**Acceptance criteria**
<every AC in full, *(my reading)* marks included>

**Not building:** <out of scope, one line>

**Questions (I will not build until these are answered)**
<every question in full, with options and the recommended one; or "No questions">

**Files:** create `<path>` · change `<path>`
**Risks:** <the ones that matter; or "none beyond the usual ownership and validation checks">
**Size:** <S / M / L> · <n> files
<if L: "This is bigger than an idea. I recommend writing a Dev + QA story first, or splitting it into: …">
<size S and no --quick: This is small. Reply `confirm quick` to skip the separate code reviewer.>

<n> test cases and the full story: `<path to story.md>` · Plan: `<path to plan.md>`

**Confirm the story and the plan, or tell me what to change.**
