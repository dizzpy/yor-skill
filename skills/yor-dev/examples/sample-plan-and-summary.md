# Sample: Story 3.2 (Guest cancels a booking)

A worked example for a made-up project ("Acme Bookings") showing the level of detail of `plan.md` (Phase 3) and `summary.md` (Phase 7). For people to read; the skills do not load it. In the chat, Yor sends a shorter version with every question, the risks and the commit commands, and links to these files. Questions, file names and numbers are illustrative. Do not copy them into a real story.

---

## Phase 3: plan.md

**Branch:** `feat/story-3.2-guest-cancel-booking` from `origin/development` @ `4f2a91c` · **Dev:** @alex · **QA:** @sam · **Flags:** none
**Gates:** Dependencies 3.1 on development ✅ · Design B4/B5 desktop + mobile ✅ · SRS FR-021, FR-022, BR-009 read · Migration additive

### 1. What I understood
A signed-in guest can cancel their own upcoming booking from the booking page (B4) after confirming in a dialog. The status goes CONFIRMED → CANCELLED, the room night is released, and B5 shows the cancellation with any fee. Cancelling within 24 hours of check-in charges one night (BR-009). A double click must cancel once only, and nobody can cancel someone else's booking.

### 2. Questions
1. **Fee wording**: AC4 says "show the fee"; the design shows "Cancellation charge". Use the design wording? a) yes **(recommended)**, b) "Fee".
2. **Time zone for the 24-hour rule**: the story is silent. a) the hotel's time zone **(recommended, matches BR-009)**, b) the guest's.

### 3. Files
**Create**: `modules/bookings/cancel.ts` (+test), `modules/bookings/cancellation-fee.ts` (+test), `app/[locale]/bookings/[id]/cancelled/page.tsx`, `prisma/migrations/<ts>_booking_cancelled_at/`
**Change**: `modules/bookings/state-machine.ts` (add CANCELLED), `modules/bookings/actions.ts` (`cancelBooking`), `app/[locale]/bookings/[id]/page.tsx` (cancel button + dialog), `messages/en.json`, `e2e/bookings.spec.ts`

### 4. Before → After
| Area | Before | After |
|---|---|---|
| B4 booking page | no cancel | Cancel button + confirm dialog with the fee |
| `cancelBooking` | — | guard → ownership → status check → CONFIRMED→CANCELLED in a tx + audit |
| DB | no `cancelledAt` | `cancelledAt` column + index on `(status, checkIn)` |
| Rule | — | fee = one night if < 24h to check-in, hotel time zone (BR-009) |

### 6. Risks
- Double cancel → `updateMany({ where: { id, status: CONFIRMED } })` inside the tx; `count === 0` → `ALREADY_CANCELLED`.
- IDOR → query filters by `guestId: session.userId`; a foreign id → `NOT_FOUND` (TC-3.2-006).
- Impact → `availability.ts` reads booking status; regression: `modules/availability` unit tests + `e2e/search.spec.ts`.

### 8. Size
M · 9 files · Build: split. I build the migration, state machine and `cancelBooking`; then UI · messages · tests in parallel.

**Confirm the plan, or tell me what to change.**

---

## Phase 7: summary.md (short)

### What I built
- Cancel button and confirm dialog on B4, showing the fee when it applies
- B5 "Booking cancelled" page with the fee and the refund note
- `cancelBooking`: safe to run twice, audited, refuses other guests' bookings

### Test results
| Check | Command | Result |
|---|---|---|
| Lint | `npm run lint` | ✅ |
| Types | `npm run typecheck` | ✅ |
| Unit | `npm test -- modules/bookings` | ✅ 14 passed |
| Story e2e | `npm run e2e -- e2e/bookings.spec.ts --project=chromium -g "TC-3.2"` | ✅ 6 passed |
| Regression | `npm test -- modules/availability` + `e2e/search.spec.ts` | ✅ 9 + 4 passed |
| Audit | `npm audit --omit=dev --audit-level=high` | ✅ 0 high |
| Accessibility | axe on B4, B5 | ✅ 0 serious |
| Fresh review | reviewer agent | 1 High fixed (missing index), 1 Low listed |

### How to check it
| # | URL | Login | Try | Expect |
|---|---|---|---|---|
| 1 | `/en/bookings/<id>` | Guest | Cancel → confirm | B5, status Cancelled |
| 2 | same, check-in tomorrow | Guest | Cancel | Dialog shows a one-night charge |
| 3 | another guest's booking id | Guest | open it | Not found page |

### Commit commands (sent in the chat, not saved in summary.md)
```bash
git add prisma/
git commit -m "feat(db): add cancelledAt and status/check-in index (Story 3.2)"
git add modules/bookings/
git commit -m "feat(bookings): add cancelBooking with fee rule and audit (Story 3.2)"
git add "app/[locale]/bookings/"
git commit -m "feat(bookings): build B4 cancel dialog and B5 cancelled page (Story 3.2)"
git add messages/
git commit -m "feat(i18n): add messages for B4 cancel and B5 (Story 3.2)"
git add e2e/bookings.spec.ts
git commit -m "test(bookings): cover TC-3.2-001 to TC-3.2-006 in e2e (Story 3.2)"
git push -u origin feat/story-3.2-guest-cancel-booking
```
