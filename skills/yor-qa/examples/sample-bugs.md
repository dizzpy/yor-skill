# Bugs: Story 3.2 Guest cancels a booking

> SAMPLE for a made-up project ("Acme Bookings") showing the expected format and level of detail. The bugs, file lines and commit are invented. Do not copy them into a real report.

**Build:** `feat/story-3.2-guest-cancel-booking` @ `9c1e7b2` · **Environment:** Local · **Tester:** @sam · **Date:** 03 / 12 / 2026
**Total:** 2 (Critical 1, High 0, Medium 1, Low 0) · **Open:** 2 · **Verified fixed:** 0

---

## Bug: BUG-3.2-001 — Guest can cancel another guest's booking

@alex — please investigate.

**Test case:** `TC-3.2-006` · **AC:** `AC5` · **Severity:** Critical · **Status:** Open
**Build:** `feat/story-3.2-guest-cancel-booking` @ `9c1e7b2` · **Environment:** Local

### Description
`cancelBooking` loads the booking by `id` only and does not check it belongs to the signed-in guest. This breaks AC5 ("a guest can cancel only their own bookings") and the ownership rule in the engineering standards.

### Steps to Reproduce
1. As guest B, create a booking and copy its id from the URL.
2. Sign out; sign in as guest A.
3. Send the cancel action for B's booking id (QA script `qa-3.2.spec.ts`, test "TC-3.2-006").

### Expected
"Not found"; B's booking stays CONFIRMED (AC5).

### Actual
The action returns `{ ok: true }` and B's booking becomes CANCELLED. Screenshot: `screenshots/TC-3.2-006-idor.png`.

### Suggested Fix
`modules/bookings/cancel.ts:31` filters by `id` only. Add `guestId: session.userId` to the `where` inside the transaction.

### Functional Impact
Any signed-in guest can cancel anyone's booking and trigger fees on their account. Security and money issue.

### History
- 03 / 12 / 2026 Open (@sam, `9c1e7b2`)

---

## Bug: BUG-3.2-002 — Cancel dialog buttons overflow at 390px in German

@alex — please investigate.

**Test case:** `TC-3.2-008` · **AC:** `AC7` · **Severity:** Medium · **Status:** Open
**Build:** `feat/story-3.2-guest-cancel-booking` @ `9c1e7b2` · **Environment:** Local

### Description
On B4 in `/de` at 390px, the "Stornierung bestätigen" button runs past the dialog edge. This breaks the design rule "no fixed widths on text".

### Steps to Reproduce
1. Sign in as a guest with an upcoming booking.
2. Open `/de/bookings/<id>` at 390px width and press Cancel.

### Expected
Buttons stack full width and the text wraps (AC7, design B4 mobile).

### Actual
The button keeps a fixed `w-40` and the text is cut off. Screenshot: `screenshots/TC-3.2-008-de-390.png`.

### Suggested Fix
`components/booking/cancel-dialog.tsx:48`: replace `w-40` with `w-full sm:w-auto`.

### Functional Impact
German users on phones cannot read the confirm button and may cancel by mistake.

### History
- 03 / 12 / 2026 Open (@sam, `9c1e7b2`)

---
