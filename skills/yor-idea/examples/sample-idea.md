# Sample: an idea with no story ("Acme Bookings")

A worked example showing the level of detail of `story.md` and `plan.md` for `/yor-idea`. For people to read; the skills do not load it. In the chat, Yor sends every acceptance criterion and question, and links to these files. Names, files and numbers are illustrative. Do not copy them into a real project.

The human typed:

```
/yor-idea "let admins export the bookings list as CSV"
```

---

## Phase 3: the two files

**Will branch:** `feat/export-bookings-csv` from `origin/development` · **Flags:** none
**Gates:** Already exists no · Story overlap none (searched `docs/stories` for "export", "csv") · Out of scope ok · Design n/a (one button on an existing screen) · SRS not relevant · Migration none

### story.md

#### The idea
> let admins export the bookings list as CSV

#### What I understood
Staff with the ADMIN role can download the bookings they are looking at on the admin bookings list (`/admin/bookings`) as a CSV file. The export uses the same filters as the screen (date range, status), so what they download matches what they see. Other roles cannot export. The file must open cleanly in Excel.

#### Acceptance criteria
- **AC1** An "Export CSV" button on `/admin/bookings` downloads a CSV of the bookings that match the current filters.
- **AC2** Columns: booking ref, guest name, check-in, check-out, status, total. *(my reading)*
- **AC3** Only ADMIN can export; other roles get 403 and see no button.
- **AC4** At most 5,000 rows; above that, the button says to narrow the filters. *(my reading)*

#### Test cases
| Id | Covers | Action | Expected result |
|---|---|---|---|
| TC-idea-1-001 | AC1 | Admin filters to CONFIRMED, clicks Export CSV | File `bookings-YYYY-MM-DD.csv` with only CONFIRMED rows |
| TC-idea-1-002 | AC2 | Open the file | Header row + 6 columns in order; UTF-8 with BOM; names with commas quoted |
| TC-idea-1-003 | AC3 | STAFF user calls `/admin/bookings/export` directly | 403, no file |
| TC-idea-1-004 | AC4 | Filters match 5,001 bookings | No download; message "Narrow the filters to 5,000 bookings or fewer" |
| TC-idea-1-005 | AC1 | A guest name starts with `=` | Cell is escaped (no formula runs in Excel) |

#### Out of scope
- Excel (.xlsx) or PDF export; scheduled or emailed exports; exporting other lists.

#### Later ideas (parked, not built)
- Same export for the payments list.

#### Questions
1. **Guest phone and email in the file?** The list screen hides them. a) leave them out **(recommended: personal data, not needed)**, b) include them.
2. **Row limit**: a) 5,000 **(recommended: the list query already handles that size)**, b) no limit (streamed).

### plan.md

**Create**: `modules/bookings/export-csv.ts` (+test), `app/[locale]/admin/bookings/export/route.ts`
**Change**: `app/[locale]/admin/bookings/page.tsx` (button), `modules/bookings/queries.ts` (reuse `listBookings` filters), `messages/en.json`, `e2e/admin-bookings.spec.ts`

| Area | Before | After |
|---|---|---|
| `/admin/bookings` | list only | + Export CSV button (ADMIN only) |
| Route `/admin/bookings/export` | does not exist | GET, ADMIN guard, same filters, `text/csv` |

**Risks**: CSV injection → escape cells starting with `= + - @`. Role check on the server route, not only on the button. Same filter code as the list, so the file cannot show more than the screen.

**Commits**: `feat(bookings): add CSV export of the admin list` · `feat(i18n): add export messages` · `test(bookings): cover TC-idea-1-001 to 005`

**Size**: S · 6 files · single agent

**Confirm the story and the plan, or tell me what to change.**

---

## After the human answers "1a, 2a, go"

- `reports/idea-1/story.md` → status Approved, Decisions: "No phone/email in export", "Row limit 5,000".
- Branch `feat/export-bookings-csv` created, Phases 4–9 run as in yor-dev.
- Last line of the summary: "To test it: `/yor-qa idea-1`."
