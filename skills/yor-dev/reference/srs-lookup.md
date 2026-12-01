# Reading the SRS (only the relevant parts)

The SRS (requirements spec) path comes from the profile: `docs.srs.md` (a text export, fastest) and/or `docs.srs.pdf`. It is often not in git; that is fine.

## How to look things up

1. Collect the ids from the story's **Traceability** section, plus any ids in the acceptance criteria or Dev notes. Prefixes come from `story.trace_ids` (e.g. `FR-`, `NFR-`, `BR-`), plus named sections such as "Schedule X" or "Appendix B".
2. If the `.md` exists: search for each id (e.g. `grep -n "FR-005\|FR-007" <srs.md>`) and read about 40 lines around each hit.
3. Otherwise use the PDF:
   - Read the table of contents first (the first few pages) to find the page of each id or section.
   - Read only those pages, a few pages per id at most.
4. Write each requirement as one line in the plan: "FR-007: submission refused if required data or documents are missing".
5. **Non-functional requirements** (performance, security, availability, accessibility) that the story traces to: list them in the plan's risks section and say how you will meet and check each.

## Rules

- **Never read the whole SRS.** It wastes context and pulls in other stories' scope.
- **The story beats the SRS** (unless the profile's precedence says otherwise). Stories hold the team's later decisions. If they differ, follow the story and mention it.
- If the story is silent and the SRS says something the story does not cover, **ask** whether it is in scope.
- **No SRS configured or file missing → skip this step completely.** Write "SRS: not available" in the plan's gates line. Do not ask for it, do not stop, do not invent what it might say.
